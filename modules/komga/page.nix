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
      # @option widget = "switch"; label = "Enable @name@"; group = "Komga"; description = "Run Komga as a comics, manga, and ebook server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Komga"; min = 1; max = 65535; description = "Komga HTTP port.";
      ojuny.@optionPath@.port = 8083;

      # @option widget = "text"; label = "Subdomain"; group = "Komga"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "komga";

      # @option widget = "dropdown"; label = "Exposure"; group = "Komga"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory"; group = "Storage"; advanced = true; description = "Komga state and configuration directory.";
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/komga";
    };
  };
}
