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
      # @option widget = "switch"; label = "Enable EVCC"; group = "EVCC"; description = "Run the solar-aware EV charge controller.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "EVCC"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7070;

      # @option widget = "text"; label = "Subdomain"; group = "EVCC"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "evcc";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "EVCC"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Site title"; group = "EVCC";
      ojuny.@optionPath@.site_title = "Ojuny EVCC";

      # @option widget = "switch"; label = "MQTT"; group = "MQTT"; description = "Publish EVCC state to an MQTT broker.";
      ojuny.@optionPath@.mqtt_enabled = true;

      # @option widget = "text"; label = "MQTT host"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt_host = "127.0.0.1";

      # @option widget = "spin"; label = "MQTT port"; group = "MQTT"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.mqtt_port = 1883;

      # @option widget = "text"; label = "Environment file"; group = "Access"; advanced = true; nullable = true; description = "Optional environment file with secrets referenced from the EVCC configuration.";
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "table-attrset"; label = "Extra settings"; group = "Advanced"; columns = [ ]; description = "Additional EVCC YAML settings merged over the generated configuration.";
      ojuny.@optionPath@.settings = { };
    };
  };
}
