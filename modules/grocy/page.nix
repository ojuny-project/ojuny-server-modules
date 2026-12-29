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
      # @option widget = "switch"; label = "Enable @name@"; group = "Grocy";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Grocy"; min = 1; max = 65535; description = "Loopback port used by the Grocy web server.";
      ojuny.@optionPath@.port = 8086;

      # @option widget = "text"; label = "Subdomain"; group = "Grocy"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "grocy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "text"; label = "Currency"; group = "Grocy"; description = "ISO 4217 currency code displayed by Grocy.";
      ojuny.@optionPath@.currency = "USD";

      # @option widget = "dropdown"; label = "Entry page"; group = "Grocy"; choices = [ "stock" "shoppinglist" "recipes" "chores" "tasks" "batteries" "equipment" "calendar" "mealplan" ]; description = "Default Grocy home page.";
      ojuny.@optionPath@.entry_page = "stock";

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true; description = "Grocy data directory containing the SQLite database, storage and plugins.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/grocy";
    };
  };
}
