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
      # @option widget = "switch"; label = "Enable @name@"; group = "Alertmanager"; description = "Run Prometheus Alertmanager for the monitoring stack.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Alertmanager"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 9093;

      # @option widget = "text"; label = "Subdomain"; group = "Alertmanager"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "alertmanager";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Alertmanager"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Resolve timeout"; group = "Routing"; advanced = true;
      ojuny.@optionPath@.resolve_timeout = "5m";

      # @option widget = "text"; label = "Group wait"; group = "Routing"; advanced = true;
      ojuny.@optionPath@.group_wait = "30s";

      # @option widget = "text"; label = "Group interval"; group = "Routing"; advanced = true;
      ojuny.@optionPath@.group_interval = "5m";

      # @option widget = "text"; label = "Repeat interval"; group = "Routing"; advanced = true;
      ojuny.@optionPath@.repeat_interval = "4h";

      # @option widget = "text"; label = "Default webhook URL"; group = "Routing"; advanced = true; nullable = true;
      ojuny.@optionPath@.webhook_url = null;
    };
  };
}
