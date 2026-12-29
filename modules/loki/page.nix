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
      # @option widget = "switch"; label = "Enable @name@"; group = "Loki"; description = "Run Grafana Loki as the log aggregation store.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Loki"; min = 1; max = 65535; description = "Loki HTTP port.";
      ojuny.@optionPath@.port = 3100;

      # @option widget = "text"; label = "Subdomain"; group = "Loki"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "loki";

      # @option widget = "dropdown"; label = "Exposure"; group = "Loki"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true; description = "Loki data directory for chunks, indexes, rules, and compaction.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/loki";

      # @option widget = "text"; label = "Retention"; group = "Storage"; advanced = true; description = "Log retention period in Prometheus duration syntax, for example 720h.";
      ojuny.@optionPath@.retention = "720h";
    };
  };
}
