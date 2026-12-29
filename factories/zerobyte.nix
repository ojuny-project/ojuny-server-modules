{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "zerobyte: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "zerobyte";
    resolvedOptionPath = if optionPath != null then optionPath else "zerobyte";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl = if hasPublicHost then "https://${cfg.public_host}" else "http://${fqdn}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Zerobyte Restic backup automation web UI.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 4096;
        description = "Zerobyte web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "zerobyte";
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
        description = "Expose Zerobyte directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/zerobyte";
        description = "Directory for Zerobyte databases, repositories, volumes and Restic cache.";
      };

      app_secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/zerobyte/app-secret";
        description = "File containing the Zerobyte application secret.";
      };

      generate_app_secret = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate a random application secret when the file is empty.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file supplying additional Zerobyte settings and secrets.";
      };

      provisioning_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional JSON provisioning file for repositories and volumes.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "debug"
          "info"
          "warn"
          "error"
        ];
        default = "info";
        description = "Zerobyte log level.";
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

      systemd.services.ojuny-zerobyte-secrets = lib.mkIf (cfg.enable && cfg.generate_app_secret) {
        description = "Generate the Zerobyte application secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "zerobyte.service" ];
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

      services.zerobyte = lib.mkIf cfg.enable {
        enable = true;
        dataDir = cfg.data_dir;
        appSecretFile = cfg.app_secret_file;
        environmentFile = cfg.environment_file;
        provisioningFile = cfg.provisioning_file;
        settings = {
          BASE_URL = baseUrl;
          HOST = bindAddress;
          PORT = cfg.port;
          LOG_LEVEL = cfg.log_level;
          TRUST_PROXY = true;
        };
      };

      systemd.services.zerobyte = lib.mkIf cfg.enable {
        requires = lib.optionals cfg.generate_app_secret [ "ojuny-zerobyte-secrets.service" ];
        after = lib.optionals cfg.generate_app_secret [ "ojuny-zerobyte-secrets.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Zerobyte";
        description = "Restic backup automation web UI";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
