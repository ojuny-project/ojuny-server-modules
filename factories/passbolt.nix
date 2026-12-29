{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "passbolt: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "passbolt";
    resolvedOptionPath = if optionPath != null then optionPath else "passbolt";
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
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Passbolt as an OCI container.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "passbolt/passbolt:latest-ce";
        description = "Passbolt CE container image. Pin a tag for reproducibility.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "passbolt";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8083;
        description = "Loopback port mapped to the Passbolt container HTTP port.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/passbolt";
        description = "Directory holding the Passbolt GPG and JWT key material.";
      };

      database_host = lib.mkOption {
        type = lib.types.str;
        default = "host.docker.internal";
        description = "Database host visible from the container. host.docker.internal reaches the host gateway.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "passbolt";
        description = "Passbolt MariaDB database name.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "passbolt";
        description = "Passbolt MariaDB user name.";
      };

      database_env_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/passbolt/database.env";
        description = "Environment file containing the generated DATASOURCE_DEFAULT_PASSWORD.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Passbolt requires the reverse proxy to be enabled.";
        }
        {
          assertion = mariadbEnabled;
          message = "Passbolt requires the MariaDB service to be enabled.";
        }
        {
          assertion = builtins.match "[A-Za-z0-9_]+" cfg.database_name != null;
          message = "Passbolt database_name must contain only letters, digits and underscores.";
        }
        {
          assertion = builtins.match "[A-Za-z0-9_]+" cfg.database_user != null;
          message = "Passbolt database_user must contain only letters, digits and underscores.";
        }
      ];

      ojuny.mariadb.databases = lib.mkAfter [
        cfg.database_name
      ];

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 root root -"
        "d ${cfg.data_dir}/gpg 0750 root root -"
        "d ${cfg.data_dir}/jwt 0750 root root -"
        "d ${builtins.dirOf cfg.database_env_file} 0700 root root -"
      ];

      systemd.services.ojuny-passbolt-secrets = {
        description = "Generate the Passbolt database password";
        wantedBy = [ "multi-user.target" ];
        before = [
          "ojuny-passbolt-db.service"
          "docker-${resolvedName}.service"
        ];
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
          file=${lib.escapeShellArg cfg.database_env_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^DATASOURCE_DEFAULT_PASSWORD=' "$file"; then
            printf 'DATASOURCE_DEFAULT_PASSWORD=%s\n' "$(openssl rand -hex 24)" >> "$file"
          fi
        '';
      };

      systemd.services.ojuny-passbolt-db = {
        description = "Create the Passbolt database and user";
        wantedBy = [ "multi-user.target" ];
        requires = [
          "mysql.service"
          "ojuny-passbolt-secrets.service"
        ];
        after = [
          "mysql.service"
          "ojuny-passbolt-secrets.service"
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
          password="$(sed -n 's/^DATASOURCE_DEFAULT_PASSWORD=//p' ${lib.escapeShellArg cfg.database_env_file})"
          [ -n "$password" ] || {
            echo "missing DATASOURCE_DEFAULT_PASSWORD" >&2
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

      virtualisation.oci-containers.containers.${resolvedName} = {
        image = cfg.image;
        ports = [ "127.0.0.1:${toString cfg.port}:80/tcp" ];
        volumes = [
          "${cfg.data_dir}/gpg:/etc/passbolt/gpg"
          "${cfg.data_dir}/jwt:/etc/passbolt/jwt"
        ];
        environmentFiles = [ cfg.database_env_file ];
        environment = {
          TZ = if config.time.timeZone != null then config.time.timeZone else "UTC";
          DATASOURCE_DEFAULT_DRIVER = "Mysql";
          DATASOURCE_DEFAULT_HOST = cfg.database_host;
          DATASOURCE_DEFAULT_PORT = toString mariadbPort;
          DATASOURCE_DEFAULT_DATABASE = cfg.database_name;
          DATASOURCE_DEFAULT_USERNAME = cfg.database_user;
          PASSBOLT_FULL_BASE_URL = baseUrl;
        };
        extraOptions = [
          "--add-host=host.docker.internal:host-gateway"
        ];
      };

      systemd.services."docker-${resolvedName}" = {
        requires = [
          "ojuny-passbolt-secrets.service"
          "ojuny-passbolt-db.service"
        ];
        after = [
          "ojuny-passbolt-secrets.service"
          "ojuny-passbolt-db.service"
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Passbolt";
        description = "Team password manager with GPG-based secrets";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Services";
        health.path = "/healthcheck";
      };
    };
  }
