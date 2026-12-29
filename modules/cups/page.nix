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
      # @option widget = "switch"; label = "Enable @name@"; group = "CUPS"; description = "Run the CUPS print server with printer sharing.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "CUPS"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "cups";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "CUPS"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 631;

      # @option widget = "dropdown"; label = "Exposure"; group = "CUPS"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Share printers by default"; group = "CUPS";
      ojuny.@optionPath@.default_shared = true;

      # @option widget = "switch"; label = "Web interface"; group = "CUPS";
      ojuny.@optionPath@.web_interface = true;

      # @option widget = "switch"; label = "HPLIP drivers"; group = "Drivers"; description = "Include the HPLIP drivers for HP printers.";
      ojuny.@optionPath@.enable_hplip = false;
    };
  };
}
