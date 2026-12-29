{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "uptime-kuma: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "uptime-kuma";
    resolvedOptionPath = if optionPath != null then optionPath else "uptime_kuma";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the uptime monitor and status page.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3001;
        description = "Uptime Kuma web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "uptime-kuma";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose Uptime Kuma directly or through the reverse proxy.";
      };

      apprise_support = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Add the Apprise CLI to the service path for Apprise notifications.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.uptime-kuma = lib.mkIf cfg.enable {
        enable = true;
        appriseSupport = cfg.apprise_support;
        settings = {
          HOST = bindAddress;
          PORT = toString cfg.port;
          TZ = if config.time.timeZone != null then config.time.timeZone else "UTC";
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Uptime Kuma";
        description = "Uptime and status monitoring";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Monitoring";
        health.path = "/";
      };
    };
  }
