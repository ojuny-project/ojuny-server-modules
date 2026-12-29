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
      # @option widget = "switch"; label = "Enable Firefly III"; group = "Firefly III"; description = "Run the personal finance manager.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Firefly III"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8091;

      # @option widget = "text"; label = "Subdomain"; group = "Firefly III"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "firefly";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Firefly III"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "dropdown"; label = "Database"; group = "Database"; choices = [ "postgresql" "mariadb" ];
      ojuny.@optionPath@.database = "postgresql";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "firefly";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "firefly";

      # @option widget = "text"; label = "Site owner"; group = "Firefly III"; advanced = true; description = "Administrator email address.";
      ojuny.@optionPath@.site_owner = "admin@example.invalid";

      # @option widget = "text"; label = "Application key file"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.app_key_file = "/var/lib/ojuny/firefly-iii/app-key";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/firefly-iii/data";

      # @option widget = "table-attrset"; label = "Extra settings"; group = "Advanced"; columns = [ ]; description = "Additional Firefly III environment settings.";
      ojuny.@optionPath@.settings = { };
    };
  };
}
