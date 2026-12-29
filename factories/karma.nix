{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "karma: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "karma";
    resolvedOptionPath = if optionPath != null then optionPath else "karma";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    alertmanagerConfig = config.ojuny.alertmanager or { };
    alertmanagerPort = alertmanagerConfig.port or 9093;
    alertmanagerUrl =
      if cfg.alertmanager_url != null then
        cfg.alertmanager_url
      else
        "http://127.0.0.1:${toString alertmanagerPort}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Karma as an Alertmanager dashboard.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
        description = "Karma HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "karma";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Karma directly or through the reverse proxy.";
      };

      alertmanager_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Alertmanager URL. Defaults to the local shared Alertmanager port.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      services.karma = lib.mkIf cfg.enable {
        enable = true;
        openFirewall = false;
        settings = {
          listen = {
            address = bindAddress;
            port = cfg.port;
          };
          alertmanager.servers = [
            {
              name = "alertmanager";
              uri = alertmanagerUrl;
            }
          ];
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Karma";
        description = "Alertmanager dashboard";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Monitoring";
      };
    };
  }
