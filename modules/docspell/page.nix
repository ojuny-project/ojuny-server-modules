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
      # @option widget = "switch"; label = "Enable @name@"; group = "Docspell"; description = "Run Docspell document management with the rest server and job executor.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Docspell"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "docspell";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Docspell"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7880;

      # @option widget = "dropdown"; label = "Exposure"; group = "Docspell"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/docspell";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "docspell";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "docspell";

      # @option widget = "text"; label = "Rest server image"; group = "Images"; advanced = true;
      ojuny.@optionPath@.image_restserver = "ghcr.io/docspell/restserver:latest";

      # @option widget = "text"; label = "Job executor image"; group = "Images"; advanced = true;
      ojuny.@optionPath@.image_joex = "ghcr.io/docspell/joex:latest";
    };
  };
}
