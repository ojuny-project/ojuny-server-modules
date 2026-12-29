{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "evcc: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "evcc";
    resolvedOptionPath = if optionPath != null then optionPath else "evcc";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    generatedSettings = {
      network = {
        schema = "http";
        host = bindAddress;
        port = cfg.port;
      };
      log = "info";
      site = {
        title = cfg.site_title;
        meters = { };
      };
      meters = [ ];
      chargers = [ ];
      loadpoints = [ ];
    }
    // lib.optionalAttrs cfg.mqtt_enabled {
      mqtt = {
        broker = "${cfg.mqtt_host}:${toString cfg.mqtt_port}";
        topic = "evcc";
      };
    };
    baseUrl =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${cfg.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the EVCC EV charge controller.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7070;
        description = "Loopback HTTP port for the EVCC web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "evcc";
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
        description = "Expose the EVCC web interface directly or through the reverse proxy.";
      };

      site_title = lib.mkOption {
        type = lib.types.str;
        default = "Ojuny EVCC";
        description = "Title of the EVCC site.";
      };

      mqtt_enabled = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Publish EVCC state to an MQTT broker.";
      };

      mqtt_host = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "MQTT broker host.";
      };

      mqtt_port = lib.mkOption {
        type = lib.types.port;
        default = 1883;
        description = "MQTT broker port.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file with values referenced from settings.";
      };

      settings = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional EVCC YAML settings merged over the generated defaults.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.evcc = {
        enable = true;
        environmentFile = cfg.environment_file;
        settings = lib.recursiveUpdate generatedSettings cfg.settings;
        extraArgs = [ ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "EVCC";
        description = "Solar-aware EV charge controller";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Energy";
        health.path = "/";
      };
    };
  }
