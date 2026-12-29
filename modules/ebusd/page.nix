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
      # @option widget = "switch"; label = "Enable @name@"; group = "ebusd"; description = "Run ebusd for a local eBUS heating adapter.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "eBUS device"; group = "ebusd"; description = "eBUS device such as /dev/ttyUSB0 or a network adapter endpoint.";
      ojuny.@optionPath@.device = "/dev/ttyUSB0";

      # @option widget = "spin"; label = "Port"; group = "ebusd"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8888;

      # @option widget = "switch"; label = "Read only"; group = "ebusd"; description = "Only read from the eBUS device and never write to it.";
      ojuny.@optionPath@.readonly = false;

      # @option widget = "text"; label = "Config path"; group = "ebusd"; advanced = true; description = "Directory or URL for ebusd CSV configuration files.";
      ojuny.@optionPath@.configpath = "https://ebus.github.io/";

      # @option widget = "text"; label = "Scan config"; group = "ebusd"; advanced = true;
      ojuny.@optionPath@.scanconfig = "full";

      # @option widget = "switch"; label = "MQTT"; group = "MQTT"; description = "Publish eBUS values to MQTT.";
      ojuny.@optionPath@.mqtt.enable = true;

      # @option widget = "text"; label = "MQTT host"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt.host = "127.0.0.1";

      # @option widget = "spin"; label = "MQTT port"; group = "MQTT"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.mqtt.port = 1883;

      # @option widget = "text"; label = "MQTT username"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt.username = "";

      # @option widget = "text"; label = "MQTT password file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file containing EBUSD_MQTT_PASSWORD for the MQTT broker.";
      ojuny.@optionPath@.mqtt.password_file = null;

      # @option widget = "switch"; label = "Home Assistant discovery"; group = "MQTT"; description = "Enable Home Assistant MQTT discovery topics.";
      ojuny.@optionPath@.mqtt.home_assistant = true;

      # @option widget = "switch"; label = "Retain MQTT topics"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt.retain = false;
    };
  };
}
