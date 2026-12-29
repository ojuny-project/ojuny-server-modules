{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "zigbee2mqtt: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "zigbee2mqtt";
    resolvedOptionPath = if optionPath != null then optionPath else "zigbee2mqtt";
    cfg = config.ojuny.${resolvedOptionPath};
    mqtt = config.ojuny.mosquitto or { };
    mqttServer =
      if cfg.mqtt_server != null then
        cfg.mqtt_server
      else
        "mqtt://127.0.0.1:${toString (mqtt.port or 1883)}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Zigbee to MQTT bridge and web frontend.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
        description = "Zigbee2MQTT web frontend port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "zigbee2mqtt";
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
        description = "Expose the Zigbee2MQTT frontend directly or through the reverse proxy.";
      };

      serial_port = lib.mkOption {
        type = lib.types.str;
        default = "/dev/ttyACM0";
        description = "Zigbee coordinator serial device path.";
      };

      mqtt_server = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "MQTT broker URL. When null, the local mosquitto port is used.";
      };

      mqtt_base_topic = lib.mkOption {
        type = lib.types.str;
        default = "zigbee2mqtt";
        description = "Base MQTT topic for Zigbee2MQTT.";
      };

      mqtt_user = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional MQTT username.";
      };

      permit_join = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Permit new Zigbee devices to join the network.";
      };

      homeassistant_enabled = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Publish MQTT discovery messages for Home Assistant.";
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

      services.zigbee2mqtt = lib.mkIf cfg.enable {
        enable = true;
        settings = {
          mqtt = {
            base_topic = cfg.mqtt_base_topic;
            server = mqttServer;
          }
          // lib.optionalAttrs (cfg.mqtt_user != null) {
            user = cfg.mqtt_user;
          };
          serial.port = cfg.serial_port;
          frontend = {
            enabled = true;
            host = bindAddress;
            port = cfg.port;
          };
          permit_join = cfg.permit_join;
          homeassistant.enabled = cfg.homeassistant_enabled;
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Zigbee2MQTT";
        description = "Zigbee to MQTT bridge";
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
