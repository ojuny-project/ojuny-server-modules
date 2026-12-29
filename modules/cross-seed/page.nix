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
      # @option widget = "switch"; label = "Enable @name@"; group = "cross-seed"; description = "Run cross-seed to match existing torrents against trackers and clients.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "cross-seed"; description = "Subdomain label for the cross-seed API. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "cross-seed";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "API port"; group = "cross-seed"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 2468;

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/cross-seed";

      # @option widget = "list"; label = "Data directories"; itemLabel = "Directory"; addLabel = "Add directory"; group = "Paths"; description = "Directories searched for matching data. Empty uses the media stack download root.";
      ojuny.@optionPath@.data_dirs = [ ];

      # @option widget = "list"; label = "Link directories"; itemLabel = "Directory"; addLabel = "Add directory"; group = "Paths"; description = "Directories where cross-seed creates links. Empty uses the media stack download root.";
      ojuny.@optionPath@.link_dirs = [ ];

      # @option widget = "text"; label = "Torrent directory"; group = "Integration"; advanced = true; nullable = true; description = "Directory containing torrent files or the qBittorrent BT_backup cache. Empty derives it from media-downloads when enabled.";
      ojuny.@optionPath@.torrent_dir = null;

      # @option widget = "text"; label = "Settings file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional JSON settings file for secrets and additional CLI integrations.";
      ojuny.@optionPath@.settings_file = null;
    };
  };
}
