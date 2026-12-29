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
      # @option widget = "switch"; label = "Enable Gatus"; group = "Gatus"; description = "Run the endpoint and status monitor.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Gatus"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8095;

      # @option widget = "text"; label = "Subdomain"; group = "Gatus"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gatus";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Gatus"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "table-list"; label = "Extra endpoints"; columns = [ "name" "url" "interval" ]; columnTypes = [ "str" "str" "str" ]; addLabel = "Add endpoint"; firstValueEditable = true; group = "Monitoring"; description = "Additional HTTP endpoints checked by Gatus.";
      ojuny.@optionPath@.endpoints = [ ];
    };
  };
}
