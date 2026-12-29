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
      # @option widget = "switch"; label = "Enable @name@"; group = "GoatCounter";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "GoatCounter"; min = 1; max = 65535; description = "GoatCounter web interface port.";
      ojuny.@optionPath@.port = 8093;

      # @option widget = "text"; label = "Subdomain"; group = "GoatCounter"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "goatcounter";

      # @option widget = "dropdown"; label = "Exposure"; group = "GoatCounter"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "GoatCounter"; advanced = true; description = "Extra command-line arguments passed to goatcounter serve.";
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
