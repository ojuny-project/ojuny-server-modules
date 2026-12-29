{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "seafile: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "seafile";
    resolvedOptionPath = if optionPath != null then optionPath else "seafile";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    serverHostname = if cfg.public_host != null then cfg.public_host else fqdn;
    serverProtocol = if cfg.public_host != null && config.ojuny.proxy.tls then "https" else "http";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    secretPath = lib.escapeShellArg cfg.secret_file;
    mysql = lib.getExe' pkgs.mariadb "mysql";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Seafile file sync and share in an OCI container.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Seafile web port on the host.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "seafile";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN for shared file links.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Seafile directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/seafile";
        description = "Seafile shared data directory.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "seafileltd/seafile-mc:11.0-latest";
        description = "Seafile server container image.";
      };

      container_port = lib.mkOption {
        type = lib.types.port;
        default = 80;
        description = "Seafile HTTP port inside the container.";
      };

      database_host = lib.mkOption {
        type = lib.types.str;
        default = "host.docker.internal";
        description = "MariaDB host as seen from the container.";
      };

      database_port = lib.mkOption {
        type = lib.types.port;
        default = 3306;
        description = "MariaDB port.";
      };

      memcached_port = lib.mkOption {
        type = lib.types.port;
        default = 11211;
        description = "Shared memcached port.";
      };

      admin_email = lib.mkOption {
        type = lib.types.str;
        default = "admin@example.com";
        description = "Initial Seafile administrator email address.";
      };

      secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/seafile/seafile.env";
        description = "Environment file containing generated Seafile database and administrator secrets.";
      };

      generate_secrets = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate missing secret values in the environment file.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.seafile.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 root root -"
        "d ${builtins.dirOf cfg.secret_file} 0700 root root -"
      ];

      systemd.services."ojuny-seafile-secrets" = lib.mkIf cfg.generate_secrets {
        description = "Generate the Seafile database and administrator secrets";
        wantedBy = [ "multi-user.target" ];
        before = [
          "ojuny-seafile-db-init.service"
          "docker-seafile.service"
        ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${secretPath}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          ensure() {
            name="$1"
            if ! grep -q "^$name=" "$file"; then
              printf '%s=%s\n' "$name" "$(openssl rand -hex 24)" >> "$file"
            fi
          }
          ensure SEAFILE_MYSQL_DB_PASSWORD
          ensure INIT_SEAFILE_MYSQL_ROOT_PASSWORD
          ensure SEAFILE_ADMIN_PASSWORD
          ensure JWT_PRIVATE_KEY
          root_pass="$(sed -n 's/^INIT_SEAFILE_MYSQL_ROOT_PASSWORD=//p' "$file" | tail -n 1)"
          if ! grep -q '^DB_ROOT_PASSWD=' "$file"; then
            printf 'DB_ROOT_PASSWD=%s\n' "$root_pass" >> "$file"
          fi
          admin_pass="$(sed -n 's/^SEAFILE_ADMIN_PASSWORD=//p' "$file" | tail -n 1)"
          if ! grep -q '^INIT_SEAFILE_ADMIN_PASSWORD=' "$file"; then
            printf 'INIT_SEAFILE_ADMIN_PASSWORD=%s\n' "$admin_pass" >> "$file"
          fi
        '';
      };

      systemd.services."ojuny-seafile-db-init" = {
        description = "Ensure Seafile databases and database users exist";
        wantedBy = [ "multi-user.target" ];
        before = [ "docker-seafile.service" ];
        requires = [ "mysql.service" ] ++ lib.optional cfg.generate_secrets "ojuny-seafile-secrets.service";
        after = [ "mysql.service" ] ++ lib.optional cfg.generate_secrets "ojuny-seafile-secrets.service";
        path = [
          pkgs.coreutils
          pkgs.gnugrep
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${secretPath}
          set -a
          . "$file"
          set +a
          ${mysql} --protocol=socket -uroot -N <<SQL
          CREATE DATABASE IF NOT EXISTS ccnet_db;
          CREATE DATABASE IF NOT EXISTS seafile_db;
          CREATE DATABASE IF NOT EXISTS seahub_db;
          CREATE USER IF NOT EXISTS 'seafile'@'%' IDENTIFIED BY '$SEAFILE_MYSQL_DB_PASSWORD';
          ALTER USER 'seafile'@'%' IDENTIFIED BY '$SEAFILE_MYSQL_DB_PASSWORD';
          GRANT ALL PRIVILEGES ON ccnet_db.* TO 'seafile'@'%';
          GRANT ALL PRIVILEGES ON seafile_db.* TO 'seafile'@'%';
          GRANT ALL PRIVILEGES ON seahub_db.* TO 'seafile'@'%';
          CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '$INIT_SEAFILE_MYSQL_ROOT_PASSWORD';
          ALTER USER 'root'@'%' IDENTIFIED BY '$INIT_SEAFILE_MYSQL_ROOT_PASSWORD';
          GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
          FLUSH PRIVILEGES;
          SQL
        '';
      };

      virtualisation.oci-containers.containers.seafile = {
        image = cfg.image;
        ports = [
          "${bindAddress}:${toString cfg.port}:${toString cfg.container_port}/tcp"
        ];
        volumes = [
          "${cfg.data_dir}:/shared"
        ];
        environment = {
          SEAFILE_SERVER_HOSTNAME = serverHostname;
          SEAFILE_SERVER_PROTOCOL = serverProtocol;
          SEAFILE_SERVER_LETSENCRYPT = "false";
          SEAFILE_ADMIN_EMAIL = cfg.admin_email;
          INIT_SEAFILE_ADMIN_EMAIL = cfg.admin_email;
          DB_HOST = cfg.database_host;
          DB_PORT = toString cfg.database_port;
          SEAFILE_MYSQL_DB_HOST = cfg.database_host;
          SEAFILE_MYSQL_DB_PORT = toString cfg.database_port;
          SEAFILE_MYSQL_DB_USER = "seafile";
          TIME_ZONE = if config.time.timeZone != null then config.time.timeZone else "UTC";
          CACHE_PROVIDER = "memcached";
          MEMCACHED_HOST = "host.docker.internal";
          MEMCACHED_PORT = toString cfg.memcached_port;
        };
        environmentFiles = [ cfg.secret_file ];
        extraOptions = [
          "--add-host=host.docker.internal:host-gateway"
          "--add-host=db:host-gateway"
          "--add-host=memcached:host-gateway"
        ];
      };

      systemd.services.docker-seafile = {
        requires = [
          "ojuny-seafile-db-init.service"
        ]
        ++ lib.optional cfg.generate_secrets "ojuny-seafile-secrets.service";
        after = [
          "ojuny-seafile-db-init.service"
        ]
        ++ lib.optional cfg.generate_secrets "ojuny-seafile-secrets.service";
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Seafile";
        description = "File sync and share";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Files";
      };
    };
  }
