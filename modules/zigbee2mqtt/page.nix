# @server-module repo=@repo@ input=@input@ id=@id@ rev=@rev@ backendVersion=@backendVersion@

{ inputs, ... }:
{
  flake.modules.nixos.@moduleName@ = {
    imports = [
      (inputs.@input@.lib.@factory@ {
        name = "@name@";
        optionPath = "@optionRoot@";
        instance = @instance@;
      })
    ];

    config = {
      # @option widget = "switch"; label = "Enable @name@"; group = "Zigbee2MQTT"; description = "Run the Zigbee to MQTT bridge and web frontend.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Frontend port"; group = "Zigbee2MQTT"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8086;

      # @option widget = "text"; label = "Subdomain"; group = "Zigbee2MQTT"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "zigbee2mqtt";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Zigbee2MQTT"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Serial port"; group = "Zigbee2MQTT"; description = "Zigbee coordinator serial device path.";
      ojuny.@optionPath@.serial_port = "/dev/ttyACM0";

      # @option widget = "text"; label = "MQTT server"; group = "MQTT"; advanced = true; nullable = true; description = "MQTT broker URL. Leave empty to use the local mosquitto port.";
      ojuny.@optionPath@.mqtt_server = null;

      # @option widget = "text"; label = "MQTT base topic"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt_base_topic = "zigbee2mqtt";

      # @option widget = "text"; label = "MQTT user"; group = "MQTT"; advanced = true; nullable = true;
      ojuny.@optionPath@.mqtt_user = null;

      # @option widget = "switch"; label = "Allow joining"; group = "Zigbee2MQTT"; description = "Permit new Zigbee devices to join the network.";
      ojuny.@optionPath@.permit_join = false;

      # @option widget = "switch"; label = "Home Assistant discovery"; group = "Integration"; description = "Publish MQTT discovery messages for Home Assistant.";
      ojuny.@optionPath@.homeassistant_enabled = true;
    };
  };
}
