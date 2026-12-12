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
      # @option widget = "switch"; label = "Enable @name@"; group = "Monitoring"; description = "Run the monitoring services.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "dropdown"; label = "Glances exposure"; group = "Glances"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "direct";

      # @option widget = "switch"; label = "Glances"; group = "Glances"; visibleWhen.path = "ojuny.monitoring.enable"; visibleWhen.equals = true; description = "Run Glances for a lightweight host overview.";
      ojuny.@optionPath@.glances.enable = true;

      # @option widget = "spin"; label = "Glances port"; group = "Glances"; min = 1; max = 65535; visibleWhen.path = "ojuny.monitoring.glances.enable"; visibleWhen.equals = true;
      ojuny.@optionPath@.glances.port = 61208;

      # @option widget = "text"; label = "Glances subdomain"; group = "Glances"; visibleWhen.path = "ojuny.monitoring.glances.enable"; visibleWhen.equals = true;
      ojuny.@optionPath@.glances.host_name = "monitoring";

      # @option widget = "switch"; label = "Prometheus"; group = "Prometheus"; visibleWhen.path = "ojuny.monitoring.enable"; visibleWhen.equals = true; description = "Collect host and service metrics.";
      ojuny.@optionPath@.prometheus.enable = true;

      # @option widget = "spin"; label = "Prometheus port"; group = "Prometheus"; min = 1; max = 65535; visibleWhen.path = "ojuny.monitoring.prometheus.enable"; visibleWhen.equals = true;
      ojuny.@optionPath@.prometheus.port = 9090;

      # @option widget = "text"; label = "Prometheus subdomain"; group = "Prometheus"; visibleWhen.path = "ojuny.monitoring.prometheus.enable"; visibleWhen.equals = true;
      ojuny.@optionPath@.prometheus.host_name = "prometheus";

      # @option widget = "text"; label = "Prometheus public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.prometheus.public_host = null;

      # @option widget = "switch"; label = "Grafana"; group = "Grafana"; visibleWhen.path = "ojuny.monitoring.enable"; visibleWhen.equals = true; description = "Run Grafana with the Prometheus datasource.";
      ojuny.@optionPath@.grafana.enable = true;

      # @option widget = "spin"; label = "Grafana port"; group = "Grafana"; min = 1; max = 65535; visibleWhen.path = "ojuny.monitoring.grafana.enable"; visibleWhen.equals = true;
      ojuny.@optionPath@.grafana.port = 3002;

      # @option widget = "text"; label = "Grafana subdomain"; group = "Grafana"; visibleWhen.path = "ojuny.monitoring.grafana.enable"; visibleWhen.equals = true;
      ojuny.@optionPath@.grafana.host_name = "grafana";

      # @option widget = "text"; label = "Grafana public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.grafana.public_host = null;

      # @option widget = "text"; label = "Grafana password file"; group = "Grafana"; advanced = true;
      ojuny.@optionPath@.grafana.admin_password_file = "/var/lib/ojuny/grafana/admin.env";

      # @option widget = "text"; label = "Retention"; group = "Prometheus"; description = "Prometheus retention time, for example 30d.";
      ojuny.@optionPath@.retention = "30d";

      # @option widget = "dropdown"; label = "Scrape interval"; group = "Prometheus"; choices = [ "15s" "30s" "60s" ];
      ojuny.@optionPath@.scrape_interval = "30s";

      # @option widget = "grid-configuration"; label = "Grafana layout"; group = "Grafana"; description = "Arrange PromQL panels for the generated Grafana dashboard.";
      ojuny.@optionPath@.dashboard = {
        columns = 6;
      };
    };
  };
}
