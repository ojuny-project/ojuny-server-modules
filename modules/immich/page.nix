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
      # @option widget = "switch"; label = "Enable @name@"; group = "Immich";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Immich"; min = 1; max = 65535; description = "Immich server HTTP port.";
      ojuny.@optionPath@.port = 2283;

      # @option widget = "text"; label = "Subdomain"; group = "Immich"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "immich";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Immich"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Media directory"; group = "Paths"; description = "Directory containing uploaded photos and videos.";
      ojuny.@optionPath@.media_dir = "/var/lib/ojuny/immich";

      # @option widget = "switch"; label = "Machine learning"; group = "Immich"; description = "Run the Immich machine-learning service for faces and object search.";
      ojuny.@optionPath@.machine_learning = true;

      # @option widget = "spin"; label = "Machine-learning port"; group = "Immich"; min = 1; max = 65535; advanced = true; description = "Immich machine-learning service port.";
      ojuny.@optionPath@.machine_learning_port = 3003;

      # @option widget = "list"; label = "Acceleration devices"; itemLabel = "Device path"; addLabel = "Add device"; group = "Immich"; advanced = true; description = "Device paths exposed to Immich for hardware-accelerated transcoding.";
      ojuny.@optionPath@.acceleration_devices = [ ];
    };
  };
}
