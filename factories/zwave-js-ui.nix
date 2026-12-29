{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "zwave-js-ui: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "zwave-js-ui";
    resolvedOptionPath = if optionPath != null then optionPath else "zwave_js_ui";
    cfg = config.ojuny.${resolvedOptionPath};
    mqtt = config.ojuny.mosquitto or { };
    mqttHost = if cfg.mqtt_host != null then cfg.mqtt_host else "127.0.0.1";
    mqttPort = if cfg.mqtt_port != null then cfg.mqtt_port else (mqtt.port or 1883);
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Z-Wave JS web control UI and MQTT integration.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8091;
        description = "Z-Wave JS UI web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "zwave";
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
        description = "Expose Z-Wave JS UI directly or through the reverse proxy.";
      };

      serial_port = lib.mkOption {
        type = lib.types.str;
        default = "/dev/ttyACM0";
        description = "Z-Wave controller serial device path.";
      };

      mqtt_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "MQTT broker host. When null, the local mosquitto address is used.";
      };

      mqtt_port = lib.mkOption {
        type = lib.types.nullOr lib.types.port;
        default = null;
        description = "MQTT broker port. When null, the local mosquitto port is used.";
      };

      mqtt_name = lib.mkOption {
        type = lib.types.str;
        default = "zwave-js-ui";
        description = "MQTT gateway name advertised by Z-Wave JS UI.";
      };

      mqtt_environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file for MQTT credentials and other secrets.";
      };

      extra_settings = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional non-secret environment variables for zwave-js-ui.";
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

      services.zwave-js-ui = lib.mkIf cfg.enable {
        enable = true;
        serialPort = cfg.serial_port;
        settings = {
          HOST = bindAddress;
          PORT = toString cfg.port;
          MQTT_NAME = cfg.mqtt_name;
          MQTT_HOST = mqttHost;
          MQTT_PORT = toString mqttPort;
        }
        // cfg.extra_settings;
      };

      systemd.services.zwave-js-ui = lib.mkIf (cfg.enable && cfg.mqtt_environment_file != null) {
        serviceConfig.EnvironmentFile = [ cfg.mqtt_environment_file ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Z-Wave JS UI";
        description = "Z-Wave control UI and MQTT integration";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Home automation";
        health.path = "/";
      };
    };
  }
