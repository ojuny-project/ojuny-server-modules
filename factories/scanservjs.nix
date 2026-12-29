{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "scanservjs: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "scanservjs";
    resolvedOptionPath = if optionPath != null then optionPath else "scanservjs";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the ScanServJS web frontend for SANE scanners.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8090;
        description = "ScanServJS web port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "scanservjs";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose ScanServJS directly or through the reverse proxy.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/scanservjs";
        description = "State directory for ScanServJS scans and device data.";
      };

      scanner_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional saned host for the SANE network backend. Leave null for local scanners.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.scanservjs.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.scanservjs = {
        enable = true;
        stateDir = cfg.state_dir;
        settings = {
          host = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
          port = cfg.port;
        };
      };

      environment.etc."sane.d/net.conf" = lib.mkIf (cfg.scanner_host != null) {
        text = "${cfg.scanner_host}\n";
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "ScanServJS";
        description = "Scanner web frontend";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Hardware";
      };
    };
  }
