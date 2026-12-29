{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "ente: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "ente";
    resolvedOptionPath = if optionPath != null then optionPath else "ente";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    apiFqdn = "${cfg.api_host_name}.${serviceDomain}";
    apiPublicBase =
      if cfg.api_public_host != null && cfg.api_public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.api_public_host}"
      else
        null;
    effectiveApiOrigin =
      if cfg.api_origin != null then
        cfg.api_origin
      else if apiPublicBase != null then
        apiPublicBase
      else
        "http://${apiFqdn}";
    seaweedfs = config.ojuny.seaweedfs or { };
    garage = config.ojuny.garage or { };
    rustfs = config.ojuny.rustfs or { };
    providerS3Endpoint =
      if seaweedfs.enable or false then
        "http://127.0.0.1:${toString (seaweedfs.s3_port or 8333)}"
      else if garage.enable or false then
        garage.s3_endpoint or "http://127.0.0.1:3900"
      else if rustfs.enable or false then
        rustfs.s3_endpoint or "http://127.0.0.1:9000"
      else
        "http://127.0.0.1:3900";
    effectiveS3Endpoint = if cfg.s3_endpoint != null then cfg.s3_endpoint else providerS3Endpoint;
    stateDir = cfg.state_dir;
    envFile = "${stateDir}/ente.env";
    museumConfig = "${stateDir}/museum.yaml";
    postgresPackage = config.services.postgresql.package;
    postgresPort = config.services.postgresql.settings.port;
    baseConfigJson = pkgs.writeText "ente-museum-base.json" (
      builtins.toJSON {
        db = {
          host = "127.0.0.1";
          port = postgresPort;
          name = cfg.database_name;
          user = cfg.database_user;
        };
        s3 = {
          are_local_buckets = cfg.s3_local_buckets;
          use_path_style_urls = cfg.s3_path_style_urls;
          "b2-eu-cen" = {
            endpoint = effectiveS3Endpoint;
            region = cfg.s3_region;
            bucket = cfg.s3_bucket;
          };
        };
      }
    );
    museumConfigScript = pkgs.writeText "ente-museum-config.py" ''
      import json
      import sys

      base_path, env_path, access_path, secret_path, out_path = sys.argv[1:6]

      with open(base_path, encoding="utf-8") as handle:
          config = json.load(handle)

      secrets = {}
      with open(env_path, encoding="utf-8") as handle:
          for line in handle:
              line = line.strip()
              if "=" in line:
                  key, value = line.split("=", 1)
                  secrets[key] = value

      with open(access_path, encoding="utf-8") as handle:
          access_key = handle.read().strip()
      with open(secret_path, encoding="utf-8") as handle:
          secret_key = handle.read().strip()

      if not access_key or not secret_key:
          raise SystemExit("Ente S3 credential files must not be empty")

      config["db"]["password"] = secrets["ENTE_DB_PASSWORD"]
      bucket = config["s3"]["b2-eu-cen"]
      bucket["key"] = access_key
      bucket["secret"] = secret_key
      config["key"] = {
          "encryption": secrets["ENTE_KEY_ENCRYPTION"],
          "hash": secrets["ENTE_KEY_HASH"],
      }
      config["jwt"] = {"secret": secrets["ENTE_JWT_SECRET"]}

      with open(out_path, "w", encoding="utf-8") as handle:
          json.dump(config, handle, indent=2)
    '';
    serverUnit = "docker-${resolvedName}-server";
    webUnit = "docker-${resolvedName}-web";
    sqlIdentifier = "[A-Za-z_][A-Za-z0-9_]*";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Ente encrypted photo storage stack.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "ente";
        description = "Subdomain label for the Ente web app. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      api_host_name = lib.mkOption {
        type = lib.types.str;
        default = "ente-api";
        description = "Subdomain label for the Ente Museum API.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN for the Ente web app served with TLS.";
      };

      api_public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN for the Ente Museum API served with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3000;
        description = "Ente web app loopback port.";
      };

      api_origin = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional browser-facing API origin embedded in the web app. Empty derives it from the API host name.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/ente";
        description = "Directory holding the generated Ente configuration and secret environment file.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "ente";
        description = "PostgreSQL database name for Ente.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "ente";
        description = "PostgreSQL role owning the Ente database.";
      };

      image_server = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/ente/server:latest";
        description = "Ente Museum server container image.";
      };

      image_web = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/ente/web:latest";
        description = "Ente web app container image.";
      };

      s3_endpoint = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "S3 endpoint URL for photo storage. Empty derives it from an enabled S3 provider or uses the Garage default.";
      };

      s3_region = lib.mkOption {
        type = lib.types.str;
        default = "eu-central-2";
        description = "S3 region for the Ente bucket.";
      };

      s3_bucket = lib.mkOption {
        type = lib.types.str;
        default = "b2-eu-cen";
        description = "S3 bucket used for Ente objects.";
      };

      s3_access_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/ente/s3-access-key";
        description = "File containing the S3 access key.";
      };

      s3_secret_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/ente/s3-secret-key";
        description = "File containing the S3 secret key.";
      };

      s3_local_buckets = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow plain HTTP local S3 endpoints.";
      };

      s3_path_style_urls = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Use path-style S3 URLs for local S3-compatible stores.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Ente requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "Ente requires the PostgreSQL service to be enabled.";
        }
        {
          assertion = builtins.match sqlIdentifier cfg.database_name != null;
          message = "ojuny.ente.database_name must be a simple PostgreSQL identifier.";
        }
        {
          assertion = builtins.match sqlIdentifier cfg.database_user != null;
          message = "ojuny.ente.database_user must be a simple PostgreSQL identifier.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${stateDir} 0700 root root -"
        "d ${stateDir}/data 0755 root root -"
      ];

      systemd.services.ojuny-ente-secrets = {
        description = "Generate Ente secrets and Museum configuration";
        wantedBy = [ "multi-user.target" ];
        before = [
          "ojuny-ente-db.service"
          "${serverUnit}.service"
          "${webUnit}.service"
        ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
          pkgs.python3
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          dir=${lib.escapeShellArg stateDir}
          env_file=${lib.escapeShellArg envFile}
          config_file=${lib.escapeShellArg museumConfig}
          access_file=${lib.escapeShellArg cfg.s3_access_key_file}
          secret_file=${lib.escapeShellArg cfg.s3_secret_key_file}
          install -d -m 0700 "$dir"
          install -d -m 0755 "$dir/data"
          touch "$env_file"
          chmod 0600 "$env_file"
          ensure_hex() {
            key="$1"
            if ! grep -q "^$key=" "$env_file"; then
              printf '%s=%s\n' "$key" "$(openssl rand -hex 24)" >> "$env_file"
            fi
          }
          ensure_key() {
            key="$1"
            if ! grep -q "^$key=" "$env_file"; then
              printf '%s=%s\n' "$key" "$(openssl rand -base64 32)" >> "$env_file"
            fi
          }
          ensure_hex ENTE_DB_PASSWORD
          ensure_key ENTE_KEY_ENCRYPTION
          ensure_key ENTE_KEY_HASH
          ensure_key ENTE_JWT_SECRET
          if [ ! -r "$access_file" ]; then
            echo "missing S3 access key file: $access_file" >&2
            exit 1
          fi
          if [ ! -r "$secret_file" ]; then
            echo "missing S3 secret key file: $secret_file" >&2
            exit 1
          fi
          ${pkgs.python3}/bin/python3 ${museumConfigScript} ${baseConfigJson} "$env_file" "$access_file" "$secret_file" "$config_file"
          chmod 0644 "$config_file"
        '';
      };

      systemd.services.ojuny-ente-db = {
        description = "Create the Ente PostgreSQL role and database";
        wantedBy = [ "multi-user.target" ];
        after = [
          "postgresql.service"
          "ojuny-ente-secrets.service"
        ];
        requires = [
          "postgresql.service"
          "ojuny-ente-secrets.service"
        ];
        before = [ "${serverUnit}.service" ];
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
          password="$(sed -n 's/^ENTE_DB_PASSWORD=//p' "$file" | head -n1)"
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

      virtualisation.oci-containers.containers."${resolvedName}-server" = {
        image = cfg.image_server;
        networks = [ "host" ];
        environmentFiles = [ envFile ];
        volumes = [
          "${museumConfig}:/museum.yaml:ro"
          "${stateDir}/data:/data:ro"
        ];
      };

      virtualisation.oci-containers.containers."${resolvedName}-web" = {
        image = cfg.image_web;
        ports = [ "127.0.0.1:${toString cfg.port}:3000" ];
        environment = {
          ENTE_API_ORIGIN = effectiveApiOrigin;
        };
      };

      systemd.services.${serverUnit} = {
        wants = [ "ojuny-ente-db.service" ];
        after = [
          "ojuny-ente-db.service"
          "ojuny-ente-secrets.service"
        ];
        requires = [ "ojuny-ente-db.service" ];
      };

      systemd.services.${webUnit} = {
        wants = [ "${serverUnit}.service" ];
        after = [
          "${serverUnit}.service"
          "ojuny-ente-secrets.service"
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Ente";
        description = "Encrypted photo storage";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Photos";
        health.path = "/";
      };

      ojuny.services."${resolvedName}-api" = {
        enable = true;
        displayName = "Ente API";
        description = "Ente Museum photo API";
        port = 8080;
        protocol = "http";
        hostName = cfg.api_host_name;
        publicHost = cfg.api_public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.enable = false;
        health.path = "/ping";
      };
    };
  }
