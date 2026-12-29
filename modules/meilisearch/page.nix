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
      # @option widget = "switch"; label = "Enable @name@"; group = "Search"; description = "Run the shared Meilisearch search backend.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "HTTP port"; group = "Search"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7700;

      # @option widget = "text"; label = "Listen address"; group = "Search"; advanced = true;
      ojuny.@optionPath@.listen_address = "127.0.0.1";

      # @option widget = "dropdown"; label = "Environment"; group = "Search"; advanced = true; choices = [ "production" "development" ];
      ojuny.@optionPath@.environment = "production";

      # @option widget = "text"; label = "Master key file"; group = "Secrets"; advanced = true; nullable = true; description = "File containing the Meilisearch master key. Set to null to run without authentication.";
      ojuny.@optionPath@.master_key_file = "/var/lib/ojuny/meilisearch/master.key";

      # @option widget = "switch"; label = "Generate master key"; group = "Secrets"; description = "Generate the master key file when it is missing.";
      ojuny.@optionPath@.generate_master_key = true;
    };
  };
}
