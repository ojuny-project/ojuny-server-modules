{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "authentik: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "authentik";
    resolvedOptionPath = if optionPath != null then optionPath else "authentik";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    redisServers = lib.filterAttrs (_: server: server.enable) config.services.redis.servers;
    redisPort =
      let
        enabled = lib.attrValues redisServers;
        first = if enabled == [ ] then null else lib.head enabled;
      in
      if first == null || first.port == 0 then 6379 else first.port;

    containerSecretDir = "/var/lib/ojuny/authentik";
    secretKeyFile = "${cfg.state_dir}/secret-key";
    postgresPasswordFile = "${cfg.state_dir}/postgres-password";

    commonEnvironment = {
      AUTHENTIK_SECRET_KEY = "file://${containerSecretDir}/secret-key";
      AUTHENTIK_POSTGRESQL__HOST = "127.0.0.1";
      AUTHENTIK_POSTGRESQL__PORT = toString cfg.database_port;
      AUTHENTIK_POSTGRESQL__NAME = "authentik";
      AUTHENTIK_POSTGRESQL__USER = "authentik";
      AUTHENTIK_POSTGRESQL__PASSWORD = "file://${containerSecretDir}/postgres-password";
      AUTHENTIK_POSTGRESQL__SSLMODE = "disable";
      AUTHENTIK_CACHE__URL = "redis://127.0.0.1:${toString redisPort}/0";
      AUTHENTIK_DISABLE_UPDATE_CHECK = "true";
      AUTHENTIK_ERROR_REPORTING__ENABLED = "false";
      AUTHENTIK_STORAGE__FILE__PATH = "/data";
    };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Authentik identity provider stack.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "Authentik HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "authentik";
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
        description = "Expose Authentik directly or through the reverse proxy.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/goauthentik/server:2026.5.6";
        description = "Authentik server and worker container image.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/authentik";
        description = "Directory holding Authentik secrets and uploaded media data.";
      };

      database_port = lib.mkOption {
        type = lib.types.port;
        default = 5432;
        description = "PostgreSQL port used by Authentik.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Authentik with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "Authentik requires the shared PostgreSQL service to be enabled.";
        }
        {
          assertion = redisServers != { };
          message = "Authentik requires the shared Redis service to be enabled.";
        }
      ];

      services.postgresql.ensureDatabases = lib.mkAfter [ "authentik" ];
      services.postgresql.ensureUsers = lib.mkAfter [
        {
          name = "authentik";
          ensureDBOwnership = true;
        }
      ];

      systemd.services.ojuny-authentik-secrets = {
        description = "Generate Authentik secret key and database password";
        wantedBy = [ "multi-user.target" ];
        before = [
          "ojuny-authentik-db.service"
          "docker-authentik-server.service"
          "docker-authentik-worker.service"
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
          dir=${lib.escapeShellArg cfg.state_dir}
          install -d -m 0755 "$(dirname "$dir")"
          install -d -m 0750 -o 1000 -g 1000 "$dir" "$dir/data"

          write_secret() {
            file="$1"
            if [ ! -s "$file" ]; then
              printf '%s' "$(openssl rand -hex 32)" > "$file"
            fi
            chown 1000:1000 "$file"
            chmod 0400 "$file"
          }

          write_secret ${lib.escapeShellArg secretKeyFile}
          write_secret ${lib.escapeShellArg postgresPasswordFile}
        '';
      };

      systemd.services.ojuny-authentik-db = {
        description = "Set the Authentik PostgreSQL role password";
        wantedBy = [ "multi-user.target" ];
        requires = [
          "postgresql.service"
          "ojuny-authentik-secrets.service"
        ];
        after = [
          "postgresql.service"
          "ojuny-authentik-secrets.service"
        ];
        path = [
          config.services.postgresql.package
          pkgs.util-linux
          pkgs.coreutils
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          password="$(cat ${lib.escapeShellArg postgresPasswordFile})"
          runuser -u postgres -- psql -d postgres -v ON_ERROR_STOP=1 -v pw="$password" <<'SQL'
          ALTER ROLE authentik WITH LOGIN PASSWORD :'pw';
          SQL
        '';
      };

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      virtualisation.oci-containers.containers = {
        authentik-server = {
          image = cfg.image;
          cmd = [ "server" ];
          extraOptions = [ "--network=host" ];
          volumes = [
            "${cfg.state_dir}:/var/lib/ojuny/authentik:ro"
            "${cfg.state_dir}/data:/data"
          ];
          environment = commonEnvironment // {
            AUTHENTIK_LISTEN__HTTP = "${bind}:${toString cfg.port}";
            AUTHENTIK_LISTEN__HTTPS = "";
            AUTHENTIK_LISTEN__METRICS = "127.0.0.1:9300";
          };
        };

        authentik-worker = {
          image = cfg.image;
          cmd = [ "worker" ];
          dependsOn = [ "authentik-server" ];
          extraOptions = [ "--network=host" ];
          volumes = [
            "${cfg.state_dir}:/var/lib/ojuny/authentik:ro"
            "${cfg.state_dir}/data:/data"
          ];
          environment = commonEnvironment // {
            AUTHENTIK_LISTEN__HTTP = "";
            AUTHENTIK_LISTEN__HTTPS = "";
            AUTHENTIK_LISTEN__METRICS = "127.0.0.1:9301";
          };
        };
      };

      systemd.services.docker-authentik-server = {
        requires = [
          "ojuny-authentik-secrets.service"
          "ojuny-authentik-db.service"
        ];
        after = [
          "ojuny-authentik-secrets.service"
          "ojuny-authentik-db.service"
        ];
      };

      systemd.services.docker-authentik-worker = {
        requires = [
          "ojuny-authentik-secrets.service"
          "ojuny-authentik-db.service"
        ];
        after = [
          "ojuny-authentik-secrets.service"
          "ojuny-authentik-db.service"
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Authentik";
        description = "Identity provider";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Services";
      };
    };
  }
