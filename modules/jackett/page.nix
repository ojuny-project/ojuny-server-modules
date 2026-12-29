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
      # @option widget = "switch"; label = "Enable @name@"; group = "Jackett"; description = "Run Jackett as an indexer proxy.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Jackett"; min = 1; max = 65535; description = "Jackett web and Torznab port.";
      ojuny.@optionPath@.port = 9117;

      # @option widget = "text"; label = "Subdomain"; group = "Jackett"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "jackett";

      # @option widget = "dropdown"; label = "Exposure"; group = "Jackett"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true; description = "Jackett configuration and indexer data directory.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/jackett";
    };
  };
}
