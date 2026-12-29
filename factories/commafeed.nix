{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "commafeed: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "commafeed";
    resolvedOptionPath = if optionPath != null then optionPath else "commafeed";
    cfg = config.ojuny.${resolvedOptionPath};
    effectiveEnvironmentFile = if cfg.environment_file != null then cfg.environment_file else null;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the CommaFeed RSS reader.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "commafeed";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
        description = "CommaFeed HTTP port.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/commafeed";
        description = "Directory holding the embedded CommaFeed database and state.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file for CommaFeed secrets such as the admin password.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "CommaFeed requires the reverse proxy to be enabled.";
        }
      ];

      services.commafeed = {
        enable = true;
        stateDir = cfg.state_dir;
        environment = {
          CF_SERVER_APPLICATIONCONNECTORS_0_TYPE = "http";
          CF_SERVER_APPLICATIONCONNECTORS_0_PORT = cfg.port;
        };
        environmentFile = effectiveEnvironmentFile;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "CommaFeed";
        description = "RSS feed reader";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Feeds";
        health.path = "/";
      };
    };
  }
