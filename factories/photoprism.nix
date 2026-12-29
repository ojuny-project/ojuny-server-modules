{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "photoprism: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "photoprism";
    resolvedOptionPath = if optionPath != null then optionPath else "photoprism";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";

    mariadb = config.ojuny.mariadb or { };
    mariadbEnabled = mariadb.enable or false;
    mariadbPort = mariadb.port or 3306;
    useMariaDb = cfg.database == "mariadb";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the PhotoPrism AI-assisted photo management server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "photos";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 2342;
        description = "Loopback port used by the PhotoPrism web server.";
      };

      originals_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/photos/originals";
        description = "Directory holding original photos and videos.";
      };

      import_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/photos/import";
        description = "Directory watched for imports.";
      };

      storage_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/photos/storage";
        description = "Directory for PhotoPrism cache, sidecars and SQLite data.";
      };

      admin_user = lib.mkOption {
        type = lib.types.str;
        default = "admin";
        description = "Initial PhotoPrism administrator user name.";
      };

      admin_password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/photos/admin-password";
        description = "File containing the generated PhotoPrism administrator password.";
      };

      database = lib.mkOption {
        type = lib.types.enum [
          "sqlite"
          "mariadb"
        ];
        default = "sqlite";
        description = "Storage backend. SQLite keeps data in storage_dir; mariadb uses the shared MariaDB module.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "photoprism";
        description = "PhotoPrism database name when database is mariadb.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "photoprism";
        description = "PhotoPrism database user when database is mariadb.";
      };

      database_password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/photos/database-password";
        description = "File containing the generated database password when database is mariadb.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "PhotoPrism requires the reverse proxy to be enabled.";
        }
        {
          assertion = !useMariaDb || mariadbEnabled;
          message = "PhotoPrism database = \"mariadb\" requires the MariaDB service to be enabled.";
        }
        {
          assertion = !useMariaDb || builtins.match "[A-Za-z0-9_]+" cfg.database_name != null;
          message = "PhotoPrism database_name must contain only letters, digits and underscores.";
        }
        {
          assertion = !useMariaDb || builtins.match "[A-Za-z0-9_]+" cfg.database_user != null;
          message = "PhotoPrism database_user must contain only letters, digits and underscores.";
        }
      ];

      ojuny.mariadb.databases = lib.mkIf useMariaDb (
        lib.mkAfter [
          cfg.database_name
        ]
      );

      users.groups.photoprism = { };
      users.users.photoprism = {
        isSystemUser = true;
        group = "photoprism";
        home = cfg.storage_dir;
        description = "PhotoPrism service user";
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.originals_dir} 0750 photoprism photoprism -"
        "d ${cfg.import_dir} 0750 photoprism photoprism -"
        "d ${cfg.storage_dir} 0750 photoprism photoprism -"
      ];

      services.photoprism = {
        enable = true;
        address = "127.0.0.1";
        port = cfg.port;
        originalsPath = cfg.originals_dir;
        importPath = cfg.import_dir;
        storagePath = cfg.storage_dir;
        passwordFile = cfg.admin_password_file;
        databasePasswordFile = lib.mkIf useMariaDb cfg.database_password_file;
        settings = {
          PHOTOPRISM_SITE_URL = baseUrl;
          PHOTOPRISM_ADMIN_USER = cfg.admin_user;
          PHOTOPRISM_HTTP_COMPRESSION = "gzip";
        }
        // lib.optionalAttrs useMariaDb {
          PHOTOPRISM_DATABASE_DRIVER = "mysql";
          PHOTOPRISM_DATABASE_SERVER = "127.0.0.1:${toString mariadbPort}";
          PHOTOPRISM_DATABASE_NAME = cfg.database_name;
          PHOTOPRISM_DATABASE_USER = cfg.database_user;
        };
      };

      systemd.services.photoprism = {
        serviceConfig.DynamicUser = lib.mkForce false;
        requires = [
          "ojuny-photoprism-secrets.service"
        ]
        ++ lib.optional useMariaDb "ojuny-photoprism-db.service";
        after = [
          "ojuny-photoprism-secrets.service"
        ]
        ++ lib.optional useMariaDb "ojuny-photoprism-db.service";
      };

      systemd.services.ojuny-photoprism-secrets = {
        description = "Generate the PhotoPrism administrator and database passwords";
        wantedBy = [ "multi-user.target" ];
        before = [ "photoprism.service" ];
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
          admin=${lib.escapeShellArg cfg.admin_password_file}
          install -d -m 0700 "$(dirname "$admin")"
          if [ ! -s "$admin" ]; then
            openssl rand -hex 24 > "$admin"
          fi
          chmod 0600 "$admin"
          ${lib.optionalString useMariaDb ''
            db=${lib.escapeShellArg cfg.database_password_file}
            install -d -m 0700 "$(dirname "$db")"
            if [ ! -s "$db" ]; then
              openssl rand -hex 24 > "$db"
            fi
            chmod 0600 "$db"
          ''}
        '';
      };

      systemd.services.ojuny-photoprism-db = lib.mkIf useMariaDb {
        description = "Create the PhotoPrism database and user";
        wantedBy = [ "multi-user.target" ];
        requires = [
          "mysql.service"
          "ojuny-photoprism-secrets.service"
        ];
        after = [
          "mysql.service"
          "ojuny-photoprism-secrets.service"
        ];
        path = [
          pkgs.coreutils
          pkgs.gnused
          pkgs.mariadb
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          password="$(cat ${lib.escapeShellArg cfg.database_password_file})"
          [ -n "$password" ] || {
            echo "missing PhotoPrism database password" >&2
            exit 1
          }
          mariadb --protocol=socket --socket=/run/mysqld/mysqld.sock -u root <<SQL
          CREATE DATABASE IF NOT EXISTS ${cfg.database_name} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
          CREATE USER IF NOT EXISTS '${cfg.database_user}'@'%' IDENTIFIED BY '$password';
          ALTER USER '${cfg.database_user}'@'%' IDENTIFIED BY '$password';
          GRANT ALL PRIVILEGES ON ${cfg.database_name}.* TO '${cfg.database_user}'@'%';
          FLUSH PRIVILEGES;
          SQL
        '';
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "PhotoPrism";
        description = "AI-assisted photo management server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Photos";
        health.path = "/";
      };
    };
  }
