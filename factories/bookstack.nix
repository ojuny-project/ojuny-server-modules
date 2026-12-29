{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "bookstack: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "bookstack";
    resolvedOptionPath = if optionPath != null then optionPath else "bookstack";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    scheme = if cfg.public_host != null && config.ojuny.proxy.tls then "https" else "http";
    appUrl = if cfg.public_host != null then "${scheme}://${cfg.public_host}" else "http://${fqdn}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run BookStack wiki with a MariaDB database.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
        description = "Internal HTTP port for the BookStack nginx virtual host.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "bookstack";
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
        description = "Expose BookStack directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/bookstack";
        description = "BookStack uploads, cache and storage directory.";
      };

      app_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/bookstack/app_key";
        description = "File containing the generated Laravel application key.";
      };

      site_owner = lib.mkOption {
        type = lib.types.str;
        default = "admin@localhost";
        description = "Email address shown as the BookStack site owner.";
      };

      max_upload_size = lib.mkOption {
        type = lib.types.str;
        default = "18M";
        description = "Maximum upload size.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "BookStack with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.mysql.enable;
          message = "BookStack requires the shared MariaDB service to be enabled.";
        }
      ];

      services.mysql.ensureDatabases = lib.mkAfter [ "bookstack" ];
      services.mysql.ensureUsers = lib.mkAfter [
        {
          name = "bookstack";
          ensurePermissions = {
            "bookstack.*" = "ALL PRIVILEGES";
          };
        }
      ];

      systemd.services.ojuny-bookstack-secrets = {
        description = "Generate the BookStack application key";
        wantedBy = [ "multi-user.target" ];
        before = [ "bookstack-setup.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.app_key_file}
          install -d -m 0700 -o bookstack -g bookstack "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf 'base64:%s' "$(openssl rand -base64 32)" > "$file"
          fi
          chown bookstack:bookstack "$file"
          chmod 0400 "$file"
        '';
      };

      systemd.services.bookstack-setup = {
        requires = [ "ojuny-bookstack-secrets.service" ];
        after = [ "ojuny-bookstack-secrets.service" ];
      };

      services.bookstack = {
        enable = true;
        hostname = fqdn;
        dataDir = cfg.data_dir;
        maxUploadSize = cfg.max_upload_size;
        nginx = {
          listen = [
            {
              addr = bind;
              port = cfg.port;
              ssl = false;
            }
          ];
          serverAliases = lib.optional (cfg.public_host != null) cfg.public_host;
          enableACME = false;
          forceSSL = false;
          onlySSL = false;
          addSSL = false;
        };
        settings = {
          APP_ENV = "production";
          APP_KEY_FILE = cfg.app_key_file;
          APP_URL = appUrl;
          DB_CONNECTION = "mysql";
          DB_HOST = "localhost";
          DB_PORT = 3306;
          DB_DATABASE = "bookstack";
          DB_USERNAME = "bookstack";
          DB_SOCKET = "/run/mysqld/mysqld.sock";
          SITE_OWNER = cfg.site_owner;
          LOG_CHANNEL = "stdout";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "BookStack";
        description = "Wiki and runbook documentation";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Office";
      };
    };
  }
