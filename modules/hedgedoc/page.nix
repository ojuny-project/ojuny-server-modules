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
      # @option widget = "switch"; label = "Enable @name@"; group = "HedgeDoc";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "HedgeDoc"; min = 1; max = 65535; description = "HedgeDoc web port.";
      ojuny.@optionPath@.port = 3005;

      # @option widget = "text"; label = "Subdomain"; group = "HedgeDoc"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "hedgedoc";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "HedgeDoc"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Allow registration"; group = "HedgeDoc"; description = "Allow visitors to register new HedgeDoc accounts.";
      ojuny.@optionPath@.allow_registration = false;
    };
  };
}
