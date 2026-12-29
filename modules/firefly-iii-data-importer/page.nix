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
      # @option widget = "switch"; label = "Enable Firefly III Data Importer"; group = "Importer"; description = "Run the Firefly III transaction import companion.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Importer"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8092;

      # @option widget = "text"; label = "Subdomain"; group = "Importer"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "firefly-importer";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Importer"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/firefly-iii-data-importer";

      # @option widget = "text"; label = "Firefly III URL"; group = "Integration"; advanced = true; nullable = true; description = "Base URL of Firefly III. Empty derives it from the firefly-iii module.";
      ojuny.@optionPath@.firefly_url = null;

      # @option widget = "text"; label = "Access token file"; group = "Secrets"; advanced = true; nullable = true; description = "File containing the Firefly III personal access token.";
      ojuny.@optionPath@.access_token_file = null;

      # @option widget = "table-attrset"; label = "Extra settings"; group = "Advanced"; columns = [ ]; description = "Additional importer environment settings.";
      ojuny.@optionPath@.settings = { };
    };
  };
}
