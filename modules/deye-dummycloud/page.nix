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
      # @option widget = "switch"; label = "Enable @name@"; group = "Deye"; description = "Run the local Deye solar inverter cloud emulator.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "MQTT broker URL"; group = "MQTT"; description = "MQTT broker URL used to publish inverter telemetry.";
      ojuny.@optionPath@.mqtt_broker_url = "mqtt://127.0.0.1:1883";

      # @option widget = "text"; label = "MQTT username"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt_username = "";

      # @option widget = "text"; label = "MQTT password file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file containing MQTT_PASSWORD for the MQTT broker.";
      ojuny.@optionPath@.mqtt_password_file = null;
    };
  };
}
