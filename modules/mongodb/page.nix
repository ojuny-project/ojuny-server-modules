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
      # @option widget = "switch"; label = "Enable @name@"; group = "MongoDB"; description = "Run the shared MongoDB document database host.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "TCP port"; group = "MongoDB"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 27017;

      # @option widget = "text"; label = "Bind address"; group = "MongoDB"; advanced = true;
      ojuny.@optionPath@.bind_address = "127.0.0.1";

      # @option widget = "text"; label = "Database directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.db_path = "/var/lib/mongodb";

      # @option widget = "switch"; label = "Enable authentication"; group = "Secrets"; description = "Require authentication for MongoDB clients.";
      ojuny.@optionPath@.enable_auth = false;

      # @option widget = "text"; label = "Root password file"; group = "Secrets"; advanced = true; nullable = true; description = "File containing the initial MongoDB root password. Required when authentication is enabled.";
      ojuny.@optionPath@.root_password_file = null;
    };
  };
}
