{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "spoolman: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "spoolman";
    resolvedOptionPath = if optionPath != null then optionPath else "spoolman";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Spoolman filament spool inventory tracker.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7912;
        description = "Spoolman HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "spoolman";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      cors_origin = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional comma-separated CORS origin list for browser integrations.";
      };

      metrics_enabled = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Expose Prometheus metrics from Spoolman.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Spoolman requires the reverse proxy to be enabled.";
        }
      ];

      services.spoolman = {
        enable = true;
        listen = "127.0.0.1";
        port = cfg.port;
        environment = {
          SPOOLMAN_METRICS_ENABLED = lib.boolToString cfg.metrics_enabled;
        }
        // lib.optionalAttrs (cfg.cors_origin != null) {
          SPOOLMAN_CORS_ORIGIN = cfg.cors_origin;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Spoolman";
        description = "Filament spool inventory";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Tools";
      };
    };
  }
