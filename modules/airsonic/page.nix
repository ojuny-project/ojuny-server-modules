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
      # @option widget = "switch"; label = "Enable @name@"; group = "Airsonic"; description = "Run the Airsonic Subsonic-compatible music streaming server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Airsonic"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 4040;

      # @option widget = "text"; label = "Subdomain"; group = "Airsonic"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "airsonic";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Airsonic"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Airsonic"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/airsonic";

      # @option widget = "text"; label = "Music library"; group = "Airsonic"; description = "Shared music library directory that Airsonic scans.";
      ojuny.@optionPath@.music_dir = "/var/lib/ojuny/media/music";

      # @option widget = "spin"; label = "Maximum heap (MB)"; group = "Airsonic"; min = 64; max = 8192; advanced = true;
      ojuny.@optionPath@.max_memory = 512;
    };
  };
}
