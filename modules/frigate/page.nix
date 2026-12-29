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
      # @option widget = "switch"; label = "Enable Frigate"; group = "Frigate"; description = "Run the Frigate NVR server. Add at least one camera before enabling.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Frigate"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8971;

      # @option widget = "text"; label = "Subdomain"; group = "Frigate"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "frigate";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "switch"; label = "MQTT"; group = "MQTT"; description = "Publish detection events and camera state to MQTT.";
      ojuny.@optionPath@.mqtt_enabled = true;

      # @option widget = "text"; label = "MQTT host"; group = "MQTT"; advanced = true;
      ojuny.@optionPath@.mqtt_host = "127.0.0.1";

      # @option widget = "spin"; label = "MQTT port"; group = "MQTT"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.mqtt_port = 1883;

      # @option widget = "table-list"; label = "Cameras"; columns = [ "name" "stream_url" "record" "detect" ]; columnTypes = [ "str" "str" "bool" "bool" ]; addLabel = "Add camera"; firstValueEditable = true; group = "Cameras"; description = "Camera name, RTSP stream URL and stream roles.";
      ojuny.@optionPath@.cameras = [ ];
    };
  };
}
