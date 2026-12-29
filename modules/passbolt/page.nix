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
      # @option widget = "switch"; label = "Enable Passbolt"; group = "Passbolt"; description = "Run the Passbolt CE container.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Container image"; group = "Passbolt"; advanced = true;
      ojuny.@optionPath@.image = "passbolt/passbolt:latest-ce";

      # @option widget = "text"; label = "Subdomain"; group = "Passbolt";
      ojuny.@optionPath@.host_name = "passbolt";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Passbolt"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8083;

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/passbolt";

      # @option widget = "text"; label = "Database host"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_host = "host.docker.internal";

      # @option widget = "text"; label = "Database name"; group = "Database";
      ojuny.@optionPath@.database_name = "passbolt";

      # @option widget = "text"; label = "Database user"; group = "Database";
      ojuny.@optionPath@.database_user = "passbolt";

      # @option widget = "text"; label = "Database environment file"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_env_file = "/var/lib/ojuny/passbolt/database.env";
    };
  };
}
