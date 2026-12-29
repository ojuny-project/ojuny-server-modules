{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "privatebin: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "privatebin";
    resolvedOptionPath = if optionPath != null then optionPath else "privatebin";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    redis = config.ojuny.redis or { };
    redisEnabled = redis.enable or false;
    redisPort = redis.port or 6379;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run PrivateBin, a client-side encrypted pastebin.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "pastebin";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8087;
        description = "Loopback port used by the PrivateBin nginx virtual host.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/privatebin";
        description = "PrivateBin state directory for pastes, traffic limiter and purge data.";
      };

      storage = lib.mkOption {
        type = lib.types.enum [
          "filesystem"
          "redis"
        ];
        default = "filesystem";
        description = "Paste storage backend. Redis uses the shared redis module.";
      };

      discussion = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable paste discussions.";
      };

      default_format = lib.mkOption {
        type = lib.types.enum [
          "plaintext"
          "markdown"
        ];
        default = "plaintext";
        description = "Default paste formatting.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "PrivateBin requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.storage != "redis" || redisEnabled;
          message = "PrivateBin storage = \"redis\" requires the shared Redis service to be enabled.";
        }
      ];

      services.privatebin = {
        enable = true;
        enableNginx = true;
        virtualHost = fqdn;
        dataDir = cfg.data_dir;
        settings = lib.mkMerge [
          {
            main = {
              name = "PrivateBin";
              discussion = cfg.discussion;
              defaultformatter = cfg.default_format;
            };
            model.class = if cfg.storage == "redis" then "Redis" else "Filesystem";
          }
          (lib.optionalAttrs (cfg.storage == "redis") {
            model_options = {
              host = "127.0.0.1";
              port = toString redisPort;
              database = 0;
            };
          })
        ];
      };

      services.nginx.virtualHosts.${fqdn}.listen = [
        {
          addr = "127.0.0.1";
          port = cfg.port;
          ssl = false;
        }
      ];

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "PrivateBin";
        description = "Client-side encrypted pastebin";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
