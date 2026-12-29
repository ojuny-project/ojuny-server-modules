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
      # @option widget = "switch"; label = "Enable @name@"; group = "Harmonia";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Harmonia"; min = 1; max = 65535; description = "Harmonia binary cache HTTP port.";
      ojuny.@optionPath@.port = 5000;

      # @option widget = "text"; label = "Subdomain"; group = "Harmonia"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "harmonia";

      # @option widget = "dropdown"; label = "Exposure"; group = "Harmonia"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "spin"; label = "Cache priority"; group = "Harmonia"; description = "Nix cache priority advertised by Harmonia.";
      ojuny.@optionPath@.priority = 50;

      # @option widget = "text"; label = "Signing key path"; group = "Harmonia"; advanced = true; nullable = true; description = "Optional path to a Nix secret signing key used to sign the cache.";
      ojuny.@optionPath@.sign_key_path = null;
    };
  };
}
