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
      # @option widget = "switch"; label = "Enable PostgreSQL"; group = "PostgreSQL";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "PostgreSQL"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 5432;

      # @option widget = "text"; label = "Listen addresses"; group = "PostgreSQL"; description = "Addresses PostgreSQL listens on. Use * to accept remote connections.";
      ojuny.@optionPath@.listen_addresses = "127.0.0.1";

      # @option widget = "list"; label = "Databases"; itemLabel = "Database"; addLabel = "Add database"; group = "PostgreSQL"; description = "Each database creates a same-name owner role.";
      ojuny.@optionPath@.databases = [ ];
    };
  };
}
