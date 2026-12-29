{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "autobrr: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "autobrr";
    resolvedOptionPath = if optionPath != null then optionPath else "autobrr";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run autobrr to watch announce feeds and trigger downloads.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7474;
        description = "Autobrr web UI and API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "autobrr";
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
        description = "Expose autobrr directly or through the reverse proxy.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "TRACE"
          "DEBUG"
          "INFO"
          "WARN"
          "ERROR"
        ];
        default = "INFO";
        description = "Autobrr log level.";
      };

      check_for_updates = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow autobrr to check for new releases.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Autobrr with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.autobrr = {
        enable = true;
        openFirewall = false;
        settings = {
          host = bind;
          port = cfg.port;
          logLevel = cfg.log_level;
          checkForUpdates = cfg.check_for_updates;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Autobrr";
        description = "Announce-feed download automation";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Media";
      };
    };
  }
