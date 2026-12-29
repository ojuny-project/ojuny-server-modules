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
      # @option widget = "switch"; label = "Enable @name@"; group = "Mainsail"; description = "Run Mainsail as the Klipper control web frontend.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Mainsail"; min = 1; max = 65535; description = "Mainsail nginx HTTP port.";
      ojuny.@optionPath@.port = 8084;

      # @option widget = "text"; label = "Subdomain"; group = "Mainsail"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "mainsail";

      # @option widget = "dropdown"; label = "Exposure"; group = "Mainsail"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";
    };
  };
}
