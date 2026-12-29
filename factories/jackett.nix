{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "jackett: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "jackett";
    resolvedOptionPath = if optionPath != null then optionPath else "jackett";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Jackett as an indexer proxy.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9117;
        description = "Jackett web and Torznab port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "jackett";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Jackett directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/jackett";
        description = "Jackett configuration and indexer data directory.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      services.jackett = lib.mkIf cfg.enable {
        enable = true;
        port = cfg.port;
        dataDir = cfg.data_dir;
        openFirewall = false;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Jackett";
        description = "Indexer proxy and Torznab API";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Media";
      };
    };
  }
