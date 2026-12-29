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
      # @option widget = "switch"; label = "Enable PhotoPrism"; group = "PhotoPrism";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "PhotoPrism";
      ojuny.@optionPath@.host_name = "photos";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "PhotoPrism"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 2342;

      # @option widget = "text"; label = "Originals directory"; group = "Storage";
      ojuny.@optionPath@.originals_dir = "/var/lib/ojuny/photos/originals";

      # @option widget = "text"; label = "Import directory"; group = "Storage";
      ojuny.@optionPath@.import_dir = "/var/lib/ojuny/photos/import";

      # @option widget = "text"; label = "Storage directory"; group = "Storage";
      ojuny.@optionPath@.storage_dir = "/var/lib/ojuny/photos/storage";

      # @option widget = "text"; label = "Admin user"; group = "Access";
      ojuny.@optionPath@.admin_user = "admin";

      # @option widget = "text"; label = "Admin password file"; group = "Access"; advanced = true;
      ojuny.@optionPath@.admin_password_file = "/var/lib/ojuny/photos/admin-password";

      # @option widget = "dropdown"; label = "Database"; group = "Database"; choices = [ "sqlite" "mariadb" ]; description = "MariaDB uses the shared MariaDB module.";
      ojuny.@optionPath@.database = "sqlite";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "photoprism";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "photoprism";

      # @option widget = "text"; label = "Database password file"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_password_file = "/var/lib/ojuny/photos/database-password";
    };
  };
}
