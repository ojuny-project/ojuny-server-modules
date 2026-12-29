{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "goatcounter: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "goatcounter";
    resolvedOptionPath = if optionPath != null then optionPath else "goatcounter";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run GoatCounter lightweight web analytics.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8093;
        description = "GoatCounter web interface port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "goatcounter";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose GoatCounter directly or through the reverse proxy.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra command-line arguments passed to goatcounter serve.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.goatcounter.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.goatcounter = {
        enable = true;
        address = listenAddress;
        port = cfg.port;
        proxy = cfg.expose == "proxy";
        extraArgs = cfg.extra_args;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "GoatCounter";
        description = "Privacy-friendly web analytics";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
