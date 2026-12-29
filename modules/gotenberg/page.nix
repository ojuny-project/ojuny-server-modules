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
      # @option widget = "switch"; label = "Enable @name@"; group = "Gotenberg";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Gotenberg"; min = 1; max = 65535; description = "Gotenberg HTTP port.";
      ojuny.@optionPath@.port = 3001;

      # @option widget = "text"; label = "Subdomain"; group = "Gotenberg"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gotenberg";

      # @option widget = "dropdown"; label = "Exposure"; group = "Gotenberg"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Basic authentication"; group = "Gotenberg"; advanced = true; description = "Require HTTP basic authentication with credentials from the environment file.";
      ojuny.@optionPath@.enable_basic_auth = false;

      # @option widget = "text"; label = "Environment file"; group = "Gotenberg"; advanced = true; nullable = true; description = "Optional environment file with Gotenberg credentials or extra settings.";
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "switch"; label = "Disable remote download"; group = "Gotenberg"; description = "Reject conversion requests that download remote files through the downloadFrom field.";
      ojuny.@optionPath@.disable_download_from = true;
    };
  };
}
