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
      # @option widget = "switch"; label = "Enable @name@"; group = "Emby"; description = "Run the OCI Emby media server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Emby"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "emby";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Emby"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8096;

      # @option widget = "dropdown"; label = "Exposure"; group = "Emby"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Image"; group = "Container"; advanced = true; description = "Emby server container image. Pin a tag for reproducibility.";
      ojuny.@optionPath@.image = "emby/embyserver:latest";

      # @option widget = "text"; label = "Config directory"; group = "Paths"; advanced = true; nullable = true; description = "Emby configuration directory. Empty uses the media stack config root when available.";
      ojuny.@optionPath@.config_dir = null;

      # @option widget = "text"; label = "Media root"; group = "Paths"; advanced = true; nullable = true; description = "Media library root mounted at /media. Empty uses the media stack root when available.";
      ojuny.@optionPath@.media_root = null;

      # @option widget = "spin"; label = "UID"; group = "Container"; min = 0; max = 65535; advanced = true;
      ojuny.@optionPath@.uid = 1000;

      # @option widget = "spin"; label = "GID"; group = "Container"; min = 0; max = 65535; advanced = true;
      ojuny.@optionPath@.gid = 1000;

      # @option widget = "switch"; label = "Hardware transcoding"; group = "Emby"; description = "Pass /dev/dri into the container for hardware transcoding.";
      ojuny.@optionPath@.hardware_transcoding = false;
    };
  };
}
