{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "matter-server: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "matter-server";
    resolvedOptionPath = if optionPath != null then optionPath else "matter_server";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Matter controller service.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "matter";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5580;
        description = "Matter server WebSocket API port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the Matter server directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "critical"
          "error"
          "warning"
          "info"
          "debug"
        ];
        default = "info";
        description = "Matter server log verbosity.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.matter_server.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.matter-server = {
        enable = true;
        port = cfg.port;
        openFirewall = false;
        logLevel = cfg.log_level;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Matter Server";
        description = "Matter smart-home controller service";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.enable = false;
      };
    };
  }
