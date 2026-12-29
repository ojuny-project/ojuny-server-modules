{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "mainsail: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "mainsail";
    resolvedOptionPath = if optionPath != null then optionPath else "mainsail";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Mainsail as the Klipper control web frontend.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8084;
        description = "Mainsail nginx HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "mainsail";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Mainsail directly or through the reverse proxy.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      services.mainsail = lib.mkIf cfg.enable {
        enable = true;
        hostName = cfg.host_name;
        nginx.listen = [
          {
            addr = bindAddress;
            port = cfg.port;
            ssl = false;
          }
        ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Mainsail";
        description = "Klipper control web frontend";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Services";
      };
    };
  }
