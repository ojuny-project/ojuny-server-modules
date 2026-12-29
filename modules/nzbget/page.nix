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
      # @option widget = "switch"; label = "Enable @name@"; group = "NZBGet"; description = "Run NZBGet as a Usenet download client.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web UI port"; group = "NZBGet"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 6789;

      # @option widget = "text"; label = "Subdomain"; group = "NZBGet"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "nzbget";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "NZBGet"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Download directory"; group = "Storage"; description = "NZBGet download root. Completed and incomplete folders are created below it.";
      ojuny.@optionPath@.download_dir = "/var/lib/ojuny/nzbget";
    };
  };
}
