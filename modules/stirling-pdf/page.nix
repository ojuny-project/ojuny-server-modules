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
      # @option widget = "switch"; label = "Enable @name@"; group = "Stirling PDF"; description = "Run the Stirling PDF web toolkit.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Stirling PDF"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8083;

      # @option widget = "text"; label = "Subdomain"; group = "Stirling PDF"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "stirling-pdf";

      # @option widget = "switch"; label = "Enable login"; group = "Access"; description = "Require Stirling PDF's own login page.";
      ojuny.@optionPath@.enable_login = false;

      # @option widget = "text"; label = "Environment file"; group = "Access"; advanced = true; nullable = true; description = "Optional environment file with initial login credentials and extra settings.";
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
