{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "yopass: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "yopass";
    resolvedOptionPath = if optionPath != null then optionPath else "yopass";
    cfg = config.ojuny.${resolvedOptionPath};
    redis = config.ojuny.redis or { };
    sharedRedisEnabled = redis.enable or false;
    redisUrl =
      if cfg.redis_url != null then
        cfg.redis_url
      else
        "redis://127.0.0.1:${
          toString (if sharedRedisEnabled then redis.port or 6379 else cfg.redis_port)
        }/0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Yopass one-time secret sharing service.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 1337;
        description = "Yopass web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "yopass";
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
        description = "Expose Yopass directly or through the reverse proxy.";
      };

      redis_port = lib.mkOption {
        type = lib.types.port;
        default = 6379;
        description = "Port for the private Redis server when the shared redis page is not enabled.";
      };

      redis_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional explicit Redis connection URL.";
      };

      max_file_size = lib.mkOption {
        type = lib.types.str;
        default = "10MB";
        description = "Maximum encrypted file upload size.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file for Yopass secrets and tokens.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.redis.servers.yopass = lib.mkIf (cfg.enable && !sharedRedisEnabled) {
        enable = true;
        port = cfg.redis_port;
      };

      services.yopass = lib.mkIf cfg.enable {
        enable = true;
        environmentFile = cfg.environment_file;
        settings = {
          ADDRESS = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
          PORT = cfg.port;
          DATABASE = "redis";
          REDIS = redisUrl;
          MAX_FILE_SIZE = cfg.max_file_size;
        };
      };

      systemd.services.yopass = lib.mkIf (cfg.enable && !sharedRedisEnabled) {
        requires = [ "redis-yopass.service" ];
        after = [ "redis-yopass.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Yopass";
        description = "One-time secret sharing";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
