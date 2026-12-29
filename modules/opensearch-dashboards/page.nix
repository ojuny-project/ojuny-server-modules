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
      # @option widget = "switch"; label = "Enable @name@"; group = "Dashboards"; description = "Run OpenSearch Dashboards as the OpenSearch web UI.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Dashboards"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 5601;

      # @option widget = "text"; label = "Subdomain"; group = "Dashboards"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "dashboards";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Dashboards"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "OpenSearch URL"; group = "OpenSearch"; advanced = true; description = "Optional OpenSearch URL. Leave empty to use the local opensearch module port on loopback.";
      ojuny.@optionPath@.opensearch_url = "";

      # @option widget = "switch"; label = "Disable security plugin"; group = "Dashboards"; advanced = true;
      ojuny.@optionPath@.disable_security = true;
    };
  };
}
