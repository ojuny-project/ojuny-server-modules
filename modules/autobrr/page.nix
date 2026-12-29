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
      # @option widget = "switch"; label = "Enable @name@"; group = "Autobrr"; description = "Run autobrr to watch announce feeds and trigger downloads.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Autobrr"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 7474;

      # @option widget = "text"; label = "Subdomain"; group = "Autobrr"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "autobrr";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Autobrr"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "dropdown"; label = "Log level"; group = "Autobrr"; choices = [ "TRACE" "DEBUG" "INFO" "WARN" "ERROR" ]; advanced = true;
      ojuny.@optionPath@.log_level = "INFO";

      # @option widget = "switch"; label = "Check for updates"; group = "Autobrr"; advanced = true;
      ojuny.@optionPath@.check_for_updates = false;
    };
  };
}
