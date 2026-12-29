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
      # @option widget = "switch"; label = "Enable @name@"; group = "Home Assistant";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Home Assistant"; min = 1; max = 65535; description = "Home Assistant frontend and API port.";
      ojuny.@optionPath@.port = 8123;

      # @option widget = "text"; label = "Subdomain"; group = "Home Assistant"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "homeassistant";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Home Assistant"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Configuration directory"; group = "Paths"; advanced = true; description = "Home Assistant configuration and state directory.";
      ojuny.@optionPath@.config_dir = "/var/lib/ojuny/homeassistant";

      # @option widget = "text"; label = "Location name"; group = "Home Assistant"; description = "Home Assistant location name.";
      ojuny.@optionPath@.name = "Home";

      # @option widget = "text"; label = "Latitude"; group = "Location"; description = "Latitude used for sunrise, sunset and solar calculations.";
      ojuny.@optionPath@.latitude = "0";

      # @option widget = "text"; label = "Longitude"; group = "Location"; description = "Longitude used for sunrise, sunset and solar calculations.";
      ojuny.@optionPath@.longitude = "0";

      # @option widget = "list"; label = "Extra components"; itemLabel = "Component"; addLabel = "Add component"; group = "Home Assistant"; advanced = true; description = "Additional Home Assistant components to include in the package, for example mqtt or zha.";
      ojuny.@optionPath@.extra_components = [ ];
    };
  };
}
