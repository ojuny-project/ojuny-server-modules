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
      # @option widget = "switch"; label = "Enable @name@"; group = "Gokapi";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Gokapi"; min = 1; max = 65535; description = "Gokapi web interface port.";
      ojuny.@optionPath@.port = 8083;

      # @option widget = "text"; label = "Subdomain"; group = "Gokapi"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gokapi";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Gokapi"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Mutable settings"; group = "Gokapi"; advanced = true; description = "Allow changes made in the Gokapi admin UI to persist across restarts.";
      ojuny.@optionPath@.mutable_settings = true;
    };
  };
}
