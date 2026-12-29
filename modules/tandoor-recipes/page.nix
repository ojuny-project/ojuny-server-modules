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
      # @option widget = "switch"; label = "Enable @name@"; group = "Tandoor Recipes"; description = "Run Tandoor Recipes with the shared PostgreSQL database.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Tandoor Recipes"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8086;

      # @option widget = "text"; label = "Subdomain"; group = "Tandoor Recipes"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "tandoor";

      # @option widget = "dropdown"; label = "Exposure"; group = "Tandoor Recipes"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Database host"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_host = "/run/postgresql";

      # @option widget = "spin"; label = "Database port"; group = "Database"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.database_port = 5432;

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "tandoor_recipes";
    };
  };
}
