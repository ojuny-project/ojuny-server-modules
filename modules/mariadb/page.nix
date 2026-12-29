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
      # @option widget = "switch"; label = "Enable @name@"; group = "MariaDB"; description = "Run the shared MariaDB database host.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "MariaDB"; min = 1; max = 65535; description = "MariaDB listener port.";
      ojuny.@optionPath@.port = 3306;

      # @option widget = "list"; label = "Databases"; itemLabel = "Database"; addLabel = "Add database"; group = "MariaDB"; description = "Each database also creates a same-name user with full privileges on it.";
      ojuny.@optionPath@.databases = [ ];
    };
  };
}
