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
      # @option widget = "switch"; label = "Enable @name@"; group = "Navidrome"; description = "Run Navidrome music streaming server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Navidrome"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 4533;

      # @option widget = "text"; label = "Subdomain"; group = "Navidrome"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "navidrome";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Navidrome"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Music folder"; group = "Library"; description = "Music library directory. The default matches the media-stack music folder.";
      ojuny.@optionPath@.music_folder = "/var/lib/ojuny/media/music";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/navidrome";

      # @option widget = "text"; label = "Environment file"; group = "Access"; advanced = true; nullable = true; description = "Optional file containing ND_* variables such as ND_LASTFM_APIKEY.";
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "switch"; label = "Usage insights"; group = "Navidrome"; advanced = true;
      ojuny.@optionPath@.enable_insights = false;
    };
  };
}
