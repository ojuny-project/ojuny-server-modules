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
      # @option widget = "switch"; label = "Enable @name@"; group = "Mealie"; description = "Run the Mealie recipe manager and meal planner.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Mealie"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "recipes";

      # @option widget = "spin"; label = "HTTP port"; group = "Mealie"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 9000;

      # @option widget = "dropdown"; label = "Exposure"; group = "Mealie"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "switch"; label = "Allow signup"; group = "Mealie"; description = "Allow new users to create their own Mealie account.";
      ojuny.@optionPath@.allow_signup = false;

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "mealie";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "mealie";
    };
  };
}
