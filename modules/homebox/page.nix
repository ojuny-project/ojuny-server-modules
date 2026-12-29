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
      # @option widget = "switch"; label = "Enable @name@"; group = "Homebox";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Homebox"; min = 1; max = 65535; description = "Homebox web port.";
      ojuny.@optionPath@.port = 7745;

      # @option widget = "text"; label = "Subdomain"; group = "Homebox"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "homebox";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Homebox"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Allow registration"; group = "Homebox"; description = "Allow visitors to register new Homebox accounts.";
      ojuny.@optionPath@.allow_registration = false;
    };
  };
}
