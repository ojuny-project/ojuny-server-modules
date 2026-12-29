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
      # @option widget = "switch"; label = "Enable @name@"; group = "Grafana Alloy"; description = "Run Grafana Alloy to collect logs and host metrics.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Grafana Alloy"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 12345;

      # @option widget = "text"; label = "Subdomain"; group = "Grafana Alloy"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "alloy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Grafana Alloy"; choices = [ "proxy" "direct" "local" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Loki URL"; group = "Destinations"; nullable = true; description = "Base URL of a Loki instance. When set, journal logs are shipped.";
      ojuny.@optionPath@.loki_url = null;

      # @option widget = "text"; label = "Prometheus remote-write URL"; group = "Destinations"; nullable = true; description = "Base URL of a Prometheus remote-write endpoint. When set, host metrics are shipped.";
      ojuny.@optionPath@.prometheus_url = null;

      # @option widget = "text"; label = "Journal max age"; group = "Logs"; advanced = true;
      ojuny.@optionPath@.journal_max_age = "12h";
    };
  };
}
