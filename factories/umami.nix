{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "umami: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "umami";
    resolvedOptionPath = if optionPath != null then optionPath else "umami";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    useDatabaseUrl = cfg.database_url != null;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the privacy-friendly Umami web analytics service.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3005;
        description = "Umami web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "umami";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose Umami directly or through the reverse proxy.";
      };

      base_path = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional subdirectory prefix when hosted below the domain root.";
      };

      app_secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/umami/app-secret";
        description = "File containing the Umami application secret used to sign sessions.";
      };

      generate_secret = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate a random application secret when the secret file is empty.";
      };

      database_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional PostgreSQL connection URL. When null, Umami uses the local PostgreSQL database created for it.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${builtins.dirOf cfg.app_secret_file} 0700 root root -"
      ];

      systemd.services.ojuny-umami-secrets = lib.mkIf (cfg.enable && cfg.generate_secret) {
        description = "Generate the Umami application secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "umami.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.app_secret_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q . "$file"; then
            openssl rand -hex 32 > "$file"
          fi
        '';
      };

      services.umami = lib.mkIf cfg.enable {
        enable = true;
        createPostgresqlDatabase = !useDatabaseUrl;
        settings = {
          HOSTNAME = bindAddress;
          PORT = cfg.port;
          BASE_PATH = cfg.base_path;
          APP_SECRET_FILE = cfg.app_secret_file;
          DISABLE_TELEMETRY = true;
          DISABLE_UPDATES = true;
        }
        // lib.optionalAttrs useDatabaseUrl {
          DATABASE_URL = cfg.database_url;
        };
      };

      systemd.services.umami = lib.mkIf cfg.enable {
        requires = lib.optionals cfg.generate_secret [ "ojuny-umami-secrets.service" ];
        after = lib.optionals cfg.generate_secret [ "ojuny-umami-secrets.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Umami";
        description = "Web analytics";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/api/heartbeat";
      };
    };
  }
