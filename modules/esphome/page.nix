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
      # @option widget = "switch"; label = "Enable @name@"; group = "ESPHome"; description = "Run the ESPHome Device Builder dashboard and compiler.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "ESPHome"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "esphome";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "ESPHome"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 6052;

      # @option widget = "spin"; label = "Remote build port"; group = "ESPHome"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.remote_build_port = 6055;

      # @option widget = "dropdown"; label = "Exposure"; group = "ESPHome"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file for the ESPHome dashboard password.";
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "list"; label = "Allowed devices"; itemLabel = "Device"; addLabel = "Add device"; group = "Access"; advanced = true; description = "Device nodes ESPHome may access for serial flashing.";
      ojuny.@optionPath@.allowed_devices = [ "char-ttyS" "char-ttyUSB" ];
    };
  };
}
