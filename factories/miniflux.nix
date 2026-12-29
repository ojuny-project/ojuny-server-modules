{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "miniflux: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "miniflux";
    resolvedOptionPath = if optionPath != null then optionPath else "miniflux";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    baseUrl =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Miniflux RSS feed reader.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "miniflux";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "Miniflux HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Miniflux directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "miniflux";
        description = "PostgreSQL database name.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "miniflux";
        description = "PostgreSQL role owning the Miniflux database.";
      };

      admin_username = lib.mkOption {
        type = lib.types.str;
        default = "admin";
        description = "Initial Miniflux administrator username.";
      };

      admin_credentials_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/miniflux/admin.env";
        description = "File containing ADMIN_USERNAME and ADMIN_PASSWORD.";
      };

      generate_admin_credentials = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the admin credentials file when it is missing.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.miniflux.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "miniflux requires the shared PostgreSQL service to be enabled.";
        }
      ];

      services.postgresql = {
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_user;
            ensureDBOwnership = true;
          }
        ];
      };

      services.miniflux = {
        enable = true;
        createDatabaseLocally = false;
        adminCredentialsFile = cfg.admin_credentials_file;
        config = {
          LISTEN_ADDR = "${bindAddress}:${toString cfg.port}";
          DATABASE_URL = "user=${cfg.database_user} host=/run/postgresql dbname=${cfg.database_name}";
          BASE_URL = baseUrl;
        };
      };

      systemd.services.ojuny-miniflux-secrets = lib.mkIf cfg.generate_admin_credentials {
        description = "Generate Miniflux admin credentials";
        wantedBy = [ "multi-user.target" ];
        before = [ "miniflux.service" ];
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
          file=${lib.escapeShellArg cfg.admin_credentials_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^ADMIN_USERNAME=' "$file"; then
            printf 'ADMIN_USERNAME=%s\n' ${lib.escapeShellArg cfg.admin_username} >> "$file"
          fi
          if ! grep -q '^ADMIN_PASSWORD=' "$file"; then
            printf 'ADMIN_PASSWORD=%s\n' "$(openssl rand -hex 16)" >> "$file"
          fi
        '';
      };

      systemd.services.miniflux = lib.mkIf cfg.generate_admin_credentials {
        requires = [ "ojuny-miniflux-secrets.service" ];
        wants = [ "ojuny-miniflux-secrets.service" ];
        after = [ "ojuny-miniflux-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Miniflux";
        description = "Minimal RSS feed reader";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/healthcheck";
      };
    };
  }
