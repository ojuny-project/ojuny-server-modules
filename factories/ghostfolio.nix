{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "ghostfolio: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "ghostfolio";
    resolvedOptionPath = if optionPath != null then optionPath else "ghostfolio";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serviceHost = if hasPublicHost then cfg.public_host else "${cfg.host_name}.${serviceDomain}";
    serviceScheme = if hasPublicHost && config.ojuny.proxy.tls then "https" else "http";
    rootUrl = "${serviceScheme}://${serviceHost}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Ghostfolio investment portfolio tracker.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3333;
        description = "HTTP port for the Ghostfolio web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "ghostfolio";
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
        description = "Expose Ghostfolio directly or through the reverse proxy.";
      };

      database_create_locally = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Create the Ghostfolio database and role on the local PostgreSQL server.";
      };

      redis_create_locally = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Run a dedicated local Redis server for Ghostfolio.";
      };

      redis_host = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Redis server host.";
      };

      redis_port = lib.mkOption {
        type = lib.types.port;
        default = 6379;
        description = "Redis server port.";
      };

      env_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/ghostfolio/ghostfolio.env";
        description = "Environment file with generated application secrets.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${builtins.dirOf cfg.env_file} 0711 root root -"
      ];

      systemd.services.ojuny-ghostfolio-secrets = {
        description = "Generate Ghostfolio application secrets";
        wantedBy = [ "multi-user.target" ];
        before = [ "ghostfolio.service" ];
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
          file=${lib.escapeShellArg cfg.env_file}
          install -d -m 0711 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf 'JWT_SECRET_KEY=%s\n' "$(openssl rand -hex 32)" > "$file"
            printf 'ACCESS_TOKEN_SALT=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
          chmod 0600 "$file"
        '';
      };

      services.ghostfolio = {
        enable = true;
        openFirewall = false;
        database.createLocally = cfg.database_create_locally;
        redis.createLocally = cfg.redis_create_locally;
        environmentFiles = [ cfg.env_file ];
        settings = {
          HOST = bindAddress;
          PORT = cfg.port;
          ROOT_URL = rootUrl;
          DATABASE_URL = "postgresql://ghostfolio@localhost/ghostfolio?host=/run/postgresql";
          REDIS_HOST = cfg.redis_host;
          REDIS_PORT = cfg.redis_port;
        };
      };

      systemd.services.ghostfolio = {
        wants = [ "ojuny-ghostfolio-secrets.service" ];
        after = [ "ojuny-ghostfolio-secrets.service" ];
        requires = [ "ojuny-ghostfolio-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Ghostfolio";
        description = "Investment portfolio tracker";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Finance";
        health.path = "/api/v1/health";
      };
    };
  }
