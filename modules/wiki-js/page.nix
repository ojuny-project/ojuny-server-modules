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
      # @option widget = "switch"; label = "Enable @name@"; group = "Wiki.js"; description = "Run the Wiki.js wiki server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Wiki.js"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3006;

      # @option widget = "text"; label = "Subdomain"; group = "Wiki.js"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "wiki";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Wiki.js"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true; description = "PostgreSQL database and role name used by Wiki.js.";
      ojuny.@optionPath@.database = "wiki";

      # @option widget = "dropdown"; label = "Log level"; group = "Wiki.js"; choices = [ "error" "warn" "info" "verbose" "debug" "silly" ];
      ojuny.@optionPath@.log_level = "info";

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file providing secrets referenced from the Wiki.js configuration.";
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
