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
      # @option widget = "switch"; label = "Enable @name@"; group = "ntfy"; description = "Run ntfy-sh as a push notification server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "ntfy"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 2586;

      # @option widget = "text"; label = "Subdomain"; group = "ntfy"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "ntfy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "ntfy"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Base URL"; group = "ntfy"; advanced = true; description = "Optional public base URL. Leave empty to derive it from the subdomain or public FQDN.";
      ojuny.@optionPath@.base_url = "";

      # @option widget = "text"; label = "Environment file"; group = "Access"; advanced = true; nullable = true; description = "Optional environment file with ntfy secrets or extra configuration.";
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
