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
      # @option widget = "switch"; label = "Enable @name@"; group = "Z-Wave JS UI"; description = "Run the Z-Wave JS web control UI and MQTT integration.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Z-Wave JS UI"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8091;

      # @option widget = "text"; label = "Subdomain"; group = "Z-Wave JS UI"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "zwave";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Z-Wave JS UI"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Serial port"; group = "Z-Wave JS UI"; description = "Z-Wave controller serial device path.";
      ojuny.@optionPath@.serial_port = "/dev/ttyACM0";

      # @option widget = "text"; label = "MQTT host"; group = "MQTT"; advanced = true; nullable = true; description = "MQTT broker host. Leave empty to use the local mosquitto instance.";
      ojuny.@optionPath@.mqtt_host = null;

      # @option widget = "spin"; label = "MQTT port"; group = "MQTT"; advanced = true; nullable = true; min = 1; max = 65535; description = "MQTT broker port. Leave empty to use the local mosquitto port.";
      ojuny.@optionPath@.mqtt_port = null;

      # @option widget = "text"; label = "MQTT name"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt_name = "zwave-js-ui";

      # @option widget = "text"; label = "MQTT environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file for MQTT credentials.";
      ojuny.@optionPath@.mqtt_environment_file = null;
    };
  };
}
