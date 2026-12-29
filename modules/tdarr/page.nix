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
      # @option widget = "switch"; label = "Enable @name@"; group = "Tdarr"; description = "Run the Tdarr server and local transcoding node.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web UI port"; group = "Tdarr"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8265;

      # @option widget = "spin"; label = "API port"; group = "Tdarr"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.api_port = 8266;

      # @option widget = "text"; label = "Subdomain"; group = "Tdarr"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "tdarr";

      # @option widget = "dropdown"; label = "Exposure"; group = "Tdarr"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/tdarr";

      # @option widget = "text"; label = "Media library directory"; group = "Storage"; description = "Directory containing the media library to transcode.";
      ojuny.@optionPath@.library_dir = "/var/lib/ojuny/media";
    };
  };
}
