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
      # @option widget = "switch"; label = "Enable @name@"; group = "Gotify";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Gotify"; min = 1; max = 65535; description = "Gotify web and API port.";
      ojuny.@optionPath@.port = 8082;

      # @option widget = "text"; label = "Subdomain"; group = "Gotify"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gotify";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Gotify"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory name"; group = "Gotify"; advanced = true; description = "Directory name below /var/lib used for the Gotify database.";
      ojuny.@optionPath@.state_directory_name = "gotify-server";
    };
  };
}
