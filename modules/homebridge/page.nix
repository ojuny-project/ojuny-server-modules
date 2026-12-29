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
      # @option widget = "switch"; label = "Enable @name@"; group = "Homebridge";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Homebridge"; min = 1; max = 65535; description = "Homebridge Config UI web port.";
      ojuny.@optionPath@.port = 8581;

      # @option widget = "spin"; label = "Bridge port"; group = "Homebridge"; min = 1; max = 65535; description = "HomeKit bridge HAP port.";
      ojuny.@optionPath@.bridge_port = 51826;

      # @option widget = "text"; label = "Subdomain"; group = "Homebridge"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "homebridge";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Homebridge"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "direct";

      # @option widget = "text"; label = "Bridge name"; group = "Homebridge"; description = "HomeKit bridge display name.";
      ojuny.@optionPath@.bridge_name = "Homebridge";

      # @option widget = "text"; label = "Storage directory"; group = "Paths"; advanced = true; description = "Homebridge configuration and plugin state directory.";
      ojuny.@optionPath@.user_storage_path = "/var/lib/ojuny/homebridge";

      # @option widget = "text"; label = "Plugin directory"; group = "Paths"; advanced = true; description = "Homebridge plugin installation directory.";
      ojuny.@optionPath@.plugin_path = "/var/lib/ojuny/homebridge/node_modules";
    };
  };
}
