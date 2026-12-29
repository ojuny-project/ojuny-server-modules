{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "fluidd: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "fluidd";
    resolvedOptionPath = if optionPath != null then optionPath else "fluidd";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Serve the Fluidd Klipper web interface.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8093;
        description = "HTTP port for the Fluidd web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "fluidd";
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
        description = "Expose Fluidd directly or through the reverse proxy.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.services.moonraker.enable;
          message = "ojuny.${resolvedOptionPath}.enable requires the moonraker service to be enabled.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.fluidd = {
        enable = true;
        hostName = fqdn;
        nginx.listen = [
          {
            addr = bindAddress;
            port = cfg.port;
            ssl = false;
          }
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Fluidd";
        description = "Klipper web interface";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Tools";
        health.path = "/";
      };
    };
  }
