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
      # @option widget = "switch"; label = "Enable @name@"; group = "BentoPDF"; description = "Serve the BentoPDF static client-side PDF toolkit.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "BentoPDF"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8097;

      # @option widget = "text"; label = "Subdomain"; group = "BentoPDF"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "bentopdf";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "BentoPDF"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Simple mode"; group = "BentoPDF"; advanced = true;
      ojuny.@optionPath@.simple_mode = true;
    };
  };
}
