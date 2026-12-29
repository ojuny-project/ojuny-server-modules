{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "firefly-iii: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "firefly-iii";
    resolvedOptionPath = if optionPath != null then optionPath else "firefly_iii";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serviceHost = if hasPublicHost then cfg.public_host else fqdn;
    serviceScheme = if hasPublicHost && config.ojuny.proxy.tls then "https" else "http";
    appUrl = "${serviceScheme}://${serviceHost}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    databaseSettings = {
      APP_ENV = "production";
      APP_URL = appUrl;
      APP_KEY_FILE = cfg.app_key_file;
      APP_DEBUG = false;
      LOG_CHANNEL = "stderr";
      SITE_OWNER = cfg.site_owner;
      DB_DATABASE = cfg.database_name;
      DB_USERNAME = cfg.database_user;
    }
    // (
      if cfg.database == "mariadb" then
        {
          DB_CONNECTION = "mysql";
          DB_HOST = "localhost";
          DB_SOCKET = "/run/mysqld/mysqld.sock";
        }
      else
        {
          DB_CONNECTION = "pgsql";
          DB_HOST = "/run/postgresql";
        }
    );
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Firefly III personal finance manager.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8091;
        description = "HTTP port for the Firefly III web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "firefly";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Firefly III directly or through the reverse proxy.";
      };

      database = lib.mkOption {
        type = lib.types.enum [
          "postgresql"
          "mariadb"
        ];
        default = "postgresql";
        description = "Database engine used by Firefly III.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "firefly";
        description = "Database name.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "firefly";
        description = "Database role name. It must match the Firefly III service user.";
      };

      site_owner = lib.mkOption {
        type = lib.types.str;
        default = "admin@example.invalid";
        description = "Administrator email address used by Firefly III.";
      };

      app_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/firefly-iii/app-key";
        description = "File containing the Laravel APP_KEY. Generated when missing.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/firefly-iii/data";
        description = "Firefly III data directory.";
      };

      settings = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional Firefly III environment settings.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.database_user == "firefly";
          message = "ojuny.${resolvedOptionPath}.database_user must be \"firefly\" to match the local service user.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.users.firefly = {
        isSystemUser = true;
        group = "firefly";
        home = cfg.data_dir;
      };
      users.groups.firefly = { };

      services.postgresql = lib.mkIf (cfg.database == "postgresql") {
        enable = lib.mkDefault true;
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_user;
            ensureDBOwnership = true;
          }
        ];
      };

      services.mysql = lib.mkIf (cfg.database == "mariadb") {
        enable = lib.mkDefault true;
        package = lib.mkDefault pkgs.mariadb;
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_user;
            ensurePermissions = {
              "${cfg.database_name}.*" = "ALL PRIVILEGES";
            };
          }
        ];
      };

      systemd.tmpfiles.rules = [
        "d ${builtins.dirOf cfg.app_key_file} 0711 root root -"
        "d ${builtins.dirOf cfg.data_dir} 0711 root firefly -"
      ];

      systemd.services.ojuny-firefly-iii-secrets = {
        description = "Generate the Firefly III application key";
        wantedBy = [ "multi-user.target" ];
        before = [
          "firefly-iii-setup.service"
          "phpfpm-firefly-iii.service"
        ];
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
          install -d -m 0711 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf 'base64:%s\n' "$(head -c 32 /dev/urandom | base64 -w0)" > "$file"
          fi
          chown firefly:firefly "$file"
          chmod 0400 "$file"
        '';
      };

      systemd.services.firefly-iii-setup = {
        after = [ "ojuny-firefly-iii-secrets.service" ];
        requires = [ "ojuny-firefly-iii-secrets.service" ];
      };

      services.firefly-iii = {
        enable = true;
        user = "firefly";
        group = "firefly";
        dataDir = cfg.data_dir;
        virtualHost = serviceHost;
        settings = lib.recursiveUpdate databaseSettings cfg.settings;
      };

      services.nginx = {
        enable = true;
        virtualHosts.${fqdn} = {
          listen = [
            {
              addr = bindAddress;
              port = cfg.port;
              ssl = false;
            }
          ];
          root = "${config.services.firefly-iii.package}/public";
          locations = {
            "/" = {
              tryFiles = "$uri $uri/ /index.php?$query_string";
              index = "index.php";
              extraConfig = ''
                sendfile off;
              '';
            };
            "~ \\.php$" = {
              extraConfig = ''
                include ${config.services.nginx.package}/conf/fastcgi_params;
                fastcgi_param SCRIPT_FILENAME $request_filename;
                fastcgi_param modHeadersAvailable true;
                fastcgi_pass unix:${config.services.phpfpm.pools.firefly-iii.socket};
              '';
            };
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Firefly III";
        description = "Personal finance manager";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Finance";
        health.path = "/login";
      };
    };
  }
