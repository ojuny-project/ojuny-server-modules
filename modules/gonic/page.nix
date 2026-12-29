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
      # @option widget = "switch"; label = "Enable @name@"; group = "Gonic";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Gonic"; min = 1; max = 65535; description = "Gonic HTTP port.";
      ojuny.@optionPath@.port = 4747;

      # @option widget = "text"; label = "Subdomain"; group = "Gonic"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gonic";

      # @option widget = "dropdown"; label = "Exposure"; group = "Gonic"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Music directory"; group = "Paths"; description = "Music library directory. Defaults to the media-stack music library.";
      ojuny.@optionPath@.music_dir = "/var/lib/ojuny/media/music";

      # @option widget = "text"; label = "Podcast directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.podcast_dir = "/var/lib/ojuny/media/podcasts";

      # @option widget = "text"; label = "Playlists directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.playlists_dir = "/var/lib/ojuny/gonic/playlists";

      # @option widget = "text"; label = "Cache directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.cache_dir = "/var/lib/ojuny/gonic/cache";
    };
  };
}
