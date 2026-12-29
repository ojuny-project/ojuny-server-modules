{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "send: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "send";
    resolvedOptionPath = if optionPath != null then optionPath else "send";
    cfg = config.ojuny.${resolvedOptionPath};
    baseUrl =
      if cfg.public_host != null then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        null;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Send for expiring encrypted file shares.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 1443;
        description = "Send HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "send";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN for shared download links.";
      };

      max_file_size_mb = lib.mkOption {
        type = lib.types.ints.positive;
        default = 2048;
        description = "Maximum upload size in mebibytes.";
      };

      default_downloads = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Default number of downloads allowed for a share.";
      };

      redis_host = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Shared Redis server host.";
      };

      redis_port = lib.mkOption {
        type = lib.types.port;
        default = 6379;
        description = "Shared Redis server port.";
      };

      redis_password_file = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional file containing the Redis password.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Send requires the reverse proxy to be enabled.";
        }
      ];

      services.send = {
        enable = true;
        host = "127.0.0.1";
        port = cfg.port;
        baseUrl = baseUrl;
        environmentFile = null;
        redis = {
          createLocally = false;
          host = cfg.redis_host;
          port = cfg.redis_port;
          passwordFile = cfg.redis_password_file;
        };
        environment = {
          MAX_FILE_SIZE = cfg.max_file_size_mb * 1024 * 1024;
          DEFAULT_DOWNLOADS = cfg.default_downloads;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Send";
        description = "Expiring encrypted file sharing";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Files";
      };
    };
  }
