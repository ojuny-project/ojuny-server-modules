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
      # @option widget = "switch"; label = "Enable @name@"; group = "Service";
      ojuny.@optionPath@.enable = false;

      # @option widget = "list"; label = "PostgreSQL databases"; itemLabel = "Database"; addLabel = "Add database"; group = "PostgreSQL"; description = "Each database also creates a same-name PostgreSQL user with ownership.";
      ojuny.@optionPath@.postgresql.databases = [ ];

      # @option widget = "list"; label = "MariaDB databases"; itemLabel = "Database"; addLabel = "Add database"; group = "MariaDB"; description = "Each database also creates a same-name MariaDB user with full privileges on it.";
      ojuny.@optionPath@.mysql.databases = [ ];
    };
  };
}
