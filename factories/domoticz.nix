{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "domoticz: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "domoticz";
    resolvedOptionPath = if optionPath != null then optionPath else "domoticz";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Domoticz as a lightweight home automation hub.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "domoticz";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "Domoticz HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Domoticz directly or through the reverse proxy.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.domoticz.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.domoticz = {
        enable = true;
        bind = bindAddress;
        port = cfg.port;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Domoticz";
        description = "Home automation controller";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Home";
        health.path = "/";
      };
    };
  }
