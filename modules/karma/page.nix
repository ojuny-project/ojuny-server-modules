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
      # @option widget = "switch"; label = "Enable @name@"; group = "Karma"; description = "Run Karma as an Alertmanager dashboard.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Karma"; min = 1; max = 65535; description = "Karma HTTP port.";
      ojuny.@optionPath@.port = 8086;

      # @option widget = "text"; label = "Subdomain"; group = "Karma"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "karma";

      # @option widget = "dropdown"; label = "Exposure"; group = "Karma"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Alertmanager URL"; group = "Karma"; advanced = true; nullable = true; description = "Alertmanager URL. Leave empty to use the local shared Alertmanager port.";
      ojuny.@optionPath@.alertmanager_url = null;
    };
  };
}
