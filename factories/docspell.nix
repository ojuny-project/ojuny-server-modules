{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "docspell: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "docspell";
    resolvedOptionPath = if optionPath != null then optionPath else "docspell";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    publicBase =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    stateDir = cfg.state_dir;
    envFile = "${stateDir}/docspell.env";
    postgresPackage = config.services.postgresql.package;
    postgresPort = config.services.postgresql.settings.port;
    jdbcUrl = "jdbc:postgresql://127.0.0.1:${toString postgresPort}/${cfg.database_name}";
    timeZone = if config.time.timeZone != null then config.time.timeZone else "UTC";
    joexUnit = "docker-${resolvedName}-joex";
    restUnit = "docker-${resolvedName}-restserver";
    joexService = "${joexUnit}.service";
    restService = "${restUnit}.service";
    sqlIdentifier = "[A-Za-z_][A-Za-z0-9_]*";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Docspell document management with the rest server and job executor.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "docspell";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7880;
        description = "Docspell rest server HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the Docspell web interface directly or through the reverse proxy.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/docspell";
        description = "Directory holding the generated Docspell secret environment file.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "docspell";
        description = "PostgreSQL database name for Docspell.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "docspell";
        description = "PostgreSQL role owning the Docspell database.";
      };

      image_restserver = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/docspell/restserver:latest";
        description = "Docspell rest server container image.";
      };

      image_joex = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/docspell/joex:latest";
        description = "Docspell job executor container image.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.docspell.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "Docspell requires the PostgreSQL service to be enabled.";
        }
        {
          assertion = builtins.match sqlIdentifier cfg.database_name != null;
          message = "ojuny.docspell.database_name must be a simple PostgreSQL identifier.";
        }
        {
          assertion = builtins.match sqlIdentifier cfg.database_user != null;
          message = "ojuny.docspell.database_user must be a simple PostgreSQL identifier.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${stateDir} 0700 root root -"
      ];

      systemd.services.ojuny-docspell-secrets = {
        description = "Generate Docspell database and authentication secrets";
        wantedBy = [ "multi-user.target" ];
        before = [
          "ojuny-docspell-db.service"
          restService
          joexService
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
          file=${lib.escapeShellArg envFile}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          ensure_secret() {
            key="$1"
            if ! grep -q "^$key=" "$file"; then
              printf '%s=%s\n' "$key" "$(openssl rand -hex 24)" >> "$file"
            fi
          }
          ensure_secret DOCSPELL_SERVER_BACKEND_JDBC_PASSWORD
          ensure_secret DOCSPELL_SERVER_AUTH_SERVER__SECRET
          ensure_secret DOCSPELL_SERVER_ADMIN__ENDPOINT_SECRET
          db_password="$(sed -n 's/^DOCSPELL_SERVER_BACKEND_JDBC_PASSWORD=//p' "$file" | head -n1)"
          if ! grep -q '^DOCSPELL_JOEX_JDBC_PASSWORD=' "$file"; then
            printf 'DOCSPELL_JOEX_JDBC_PASSWORD=%s\n' "$db_password" >> "$file"
          fi
        '';
      };

      systemd.services.ojuny-docspell-db = {
        description = "Create the Docspell PostgreSQL role and database";
        wantedBy = [ "multi-user.target" ];
        after = [
          "postgresql.service"
          "ojuny-docspell-secrets.service"
        ];
        requires = [
          "postgresql.service"
          "ojuny-docspell-secrets.service"
        ];
        before = [
          restService
          joexService
        ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.util-linux
          postgresPackage
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg envFile}
          password="$(sed -n 's/^DOCSPELL_SERVER_BACKEND_JDBC_PASSWORD=//p' "$file" | head -n1)"
          psql_run() {
            ${pkgs.util-linux}/bin/runuser -u postgres -- ${postgresPackage}/bin/psql -v ON_ERROR_STOP=1 "$@"
          }
          if [ "$(psql_run -tAc "SELECT 1 FROM pg_roles WHERE rolname = '${cfg.database_user}'")" != "1" ]; then
            psql_run -c "CREATE ROLE ${cfg.database_user} LOGIN PASSWORD '$password'"
          else
            psql_run -c "ALTER ROLE ${cfg.database_user} WITH LOGIN PASSWORD '$password'"
          fi
          if [ "$(psql_run -tAc "SELECT 1 FROM pg_database WHERE datname = '${cfg.database_name}'")" != "1" ]; then
            psql_run -c "CREATE DATABASE ${cfg.database_name} OWNER ${cfg.database_user}"
          fi
        '';
      };

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      virtualisation.oci-containers.containers."${resolvedName}-joex" = {
        image = cfg.image_joex;
        networks = [ "host" ];
        environmentFiles = [ envFile ];
        environment = {
          TZ = timeZone;
          DOCSPELL_JOEX_APP__ID = "docspell-joex";
          DOCSPELL_JOEX_BASE__URL = "http://127.0.0.1:7878";
          DOCSPELL_JOEX_BIND_ADDRESS = "127.0.0.1";
          DOCSPELL_JOEX_BIND_PORT = "7878";
          DOCSPELL_JOEX_JDBC_URL = jdbcUrl;
          DOCSPELL_JOEX_JDBC_USER = cfg.database_user;
          DOCSPELL_JOEX_FULL__TEXT__SEARCH_ENABLED = "true";
          DOCSPELL_JOEX_FULL__TEXT__SEARCH_BACKEND = "postgresql";
          DOCSPELL_JOEX_FULL__TEXT__SEARCH_POSTGRESQL_USE__DEFAULT__CONNECTION = "true";
          DOCSPELL_JOEX_ADDONS_ENABLED = "false";
        };
      };

      virtualisation.oci-containers.containers."${resolvedName}-restserver" = {
        image = cfg.image_restserver;
        networks = [ "host" ];
        environmentFiles = [ envFile ];
        environment = {
          TZ = timeZone;
          DOCSPELL_SERVER_APP__NAME = "Docspell";
          DOCSPELL_SERVER_BIND_ADDRESS = bindAddress;
          DOCSPELL_SERVER_BIND_PORT = toString cfg.port;
          DOCSPELL_SERVER_INTERNAL__URL = "http://127.0.0.1:${toString cfg.port}";
          DOCSPELL_SERVER_BASE__URL = publicBase;
          DOCSPELL_SERVER_BACKEND_JDBC_URL = jdbcUrl;
          DOCSPELL_SERVER_BACKEND_JDBC_USER = cfg.database_user;
          DOCSPELL_SERVER_FULL__TEXT__SEARCH_ENABLED = "true";
          DOCSPELL_SERVER_FULL__TEXT__SEARCH_BACKEND = "postgresql";
          DOCSPELL_SERVER_FULL__TEXT__SEARCH_POSTGRESQL_USE__DEFAULT__CONNECTION = "true";
          DOCSPELL_SERVER_BACKEND_ADDONS_ENABLED = "false";
        };
      };

      systemd.services.${restUnit} = {
        wants = [ "ojuny-docspell-db.service" ];
        after = [
          "ojuny-docspell-db.service"
          "ojuny-docspell-secrets.service"
        ];
        requires = [ "ojuny-docspell-db.service" ];
      };

      systemd.services.${joexUnit} = {
        wants = [ "ojuny-docspell-db.service" ];
        after = [
          "ojuny-docspell-db.service"
          "ojuny-docspell-secrets.service"
        ];
        requires = [ "ojuny-docspell-db.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Docspell";
        description = "Document management and OCR";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Documents";
        health.path = "/";
      };
    };
  }
