{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "teedy: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "teedy";
    resolvedOptionPath = if optionPath != null then optionPath else "teedy";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    baseUrl =
      if cfg.public_host != null then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    passwordFile = lib.escapeShellArg cfg.database_password_file;
    psql = lib.escapeShellArg "${pkgs.postgresql}/bin/psql";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Teedy document management in an OCI container with PostgreSQL.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8087;
        description = "Teedy web port on the host.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "teedy";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN for Teedy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Teedy directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/teedy";
        description = "Teedy document and data directory.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "sismics/docs:v1.12";
        description = "Teedy container image.";
      };

      database_host = lib.mkOption {
        type = lib.types.str;
        default = "host.docker.internal";
        description = "PostgreSQL host as seen from the container.";
      };

      database_port = lib.mkOption {
        type = lib.types.port;
        default = 5432;
        description = "PostgreSQL port.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "teedy";
        description = "PostgreSQL database and role name.";
      };

      admin_email = lib.mkOption {
        type = lib.types.str;
        default = "admin@example.com";
        description = "Initial Teedy administrator email address.";
      };

      admin_password_hash = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Bcrypt hash for the initial administrator password. Leave empty to skip initial admin creation.";
      };

      database_password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/teedy/database.env";
        description = "Environment file containing DATABASE_PASSWORD=... for the PostgreSQL role.";
      };

      generate_database_password = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the database password when the environment file is missing.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.teedy.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 root root -"
        "d ${builtins.dirOf cfg.database_password_file} 0700 root root -"
      ];

      systemd.services.ojuny-teedy-secrets = lib.mkIf cfg.generate_database_password {
        description = "Generate the Teedy database password";
        wantedBy = [ "multi-user.target" ];
        before = [
          "ojuny-teedy-db-init.service"
          "docker-teedy.service"
        ];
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
          file=${passwordFile}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^DATABASE_PASSWORD=' "$file"; then
            printf 'DATABASE_PASSWORD=%s\n' "$(openssl rand -hex 24)" >> "$file"
          fi
          chown root:postgres "$file"
          chmod 0640 "$file"
        '';
      };

      systemd.services.ojuny-teedy-db-init = {
        description = "Ensure the Teedy PostgreSQL role and database exist";
        wantedBy = [ "multi-user.target" ];
        before = [ "docker-teedy.service" ];
        requires = [
          "postgresql.service"
        ]
        ++ lib.optional cfg.generate_database_password "ojuny-teedy-secrets.service";
        after = [
          "postgresql.service"
        ]
        ++ lib.optional cfg.generate_database_password "ojuny-teedy-secrets.service";
        path = [
          pkgs.coreutils
          pkgs.gnugrep
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "postgres";
          Group = "postgres";
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${passwordFile}
          set -a
          . "$file"
          set +a
          : "$DATABASE_PASSWORD"
          ${psql} -d postgres -v ON_ERROR_STOP=1 <<SQL
          SELECT format('CREATE ROLE %I LOGIN PASSWORD %L', '${cfg.database_name}', '$DATABASE_PASSWORD')
          WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '${cfg.database_name}')\gexec
          ALTER ROLE "${cfg.database_name}" WITH LOGIN PASSWORD '$DATABASE_PASSWORD';
          SELECT format('CREATE DATABASE %I OWNER %I', '${cfg.database_name}', '${cfg.database_name}')
          WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = '${cfg.database_name}')\gexec
          GRANT ALL PRIVILEGES ON DATABASE "${cfg.database_name}" TO "${cfg.database_name}";
          SQL
        '';
      };

      virtualisation.oci-containers.containers.teedy = {
        image = cfg.image;
        ports = [
          "${bindAddress}:${toString cfg.port}:8080/tcp"
        ];
        volumes = [
          "${cfg.data_dir}:/data"
        ];
        environment = {
          DOCS_BASE_URL = baseUrl;
          DOCS_ADMIN_EMAIL_INIT = cfg.admin_email;
          DOCS_HTTP_PORT = "8080";
          DATABASE_URL = "jdbc:postgresql://${cfg.database_host}:${toString cfg.database_port}/${cfg.database_name}";
          DATABASE_USER = cfg.database_name;
          DATABASE_POOL_SIZE = "10";
        }
        // lib.optionalAttrs (cfg.admin_password_hash != "") {
          DOCS_ADMIN_PASSWORD_INIT = cfg.admin_password_hash;
        };
        environmentFiles = [ cfg.database_password_file ];
        extraOptions = [
          "--add-host=host.docker.internal:host-gateway"
        ];
      };

      systemd.services.docker-teedy = {
        requires = [
          "ojuny-teedy-db-init.service"
        ]
        ++ lib.optional cfg.generate_database_password "ojuny-teedy-secrets.service";
        after = [
          "ojuny-teedy-db-init.service"
        ]
        ++ lib.optional cfg.generate_database_password "ojuny-teedy-secrets.service";
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Teedy";
        description = "Document management system";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Documents";
      };
    };
  }
