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
      # @option widget = "switch"; label = "Enable @name@"; group = "Nginx";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Nginx"; min = 1; max = 65535; description = "Loopback HTTP port for this instance. Use a different port for every enabled instance.";
      ojuny.@optionPath@.port = 8080;

      # @option widget = "text"; label = "DNS label"; group = "Nginx"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "@instanceName@";

      # @option widget = "text"; label = "Static root"; group = "Nginx"; nullable = true; description = "Directory served as the site root.";
      ojuny.@optionPath@.static_root = null;

      # @option widget = "text"; label = "Proxy upstream"; group = "Nginx"; nullable = true; description = "Upstream URL. Requests are proxied to it instead of the static root.";
      ojuny.@optionPath@.proxy_upstream = null;
    };
  };
}
