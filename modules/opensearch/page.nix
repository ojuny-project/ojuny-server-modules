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
      # @option widget = "switch"; label = "Enable @name@"; group = "OpenSearch"; description = "Run OpenSearch as a search and log index.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "HTTP port"; group = "OpenSearch"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 9200;

      # @option widget = "spin"; label = "Transport port"; group = "OpenSearch"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.transport_port = 9300;

      # @option widget = "text"; label = "Subdomain"; group = "OpenSearch"; description = "Subdomain label when the HTTP API is exposed through the proxy.";
      ojuny.@optionPath@.host_name = "opensearch";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "OpenSearch"; choices = [ "local" "direct" "proxy" ]; description = "Expose OpenSearch locally, directly on all interfaces or through the proxy.";
      ojuny.@optionPath@.expose = "local";

      # @option widget = "text"; label = "Cluster name"; group = "OpenSearch"; advanced = true;
      ojuny.@optionPath@.cluster_name = "ojuny";

      # @option widget = "text"; label = "Java heap"; group = "OpenSearch"; advanced = true; description = "Initial and maximum Java heap size, for example 1g or 2g.";
      ojuny.@optionPath@.java_heap = "1g";

      # @option widget = "switch"; label = "Disable security plugin"; group = "OpenSearch"; advanced = true;
      ojuny.@optionPath@.disable_security = true;
    };
  };
}
