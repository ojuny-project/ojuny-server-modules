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
      # @option widget = "switch"; label = "Enable @name@"; group = "Media";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Media root"; group = "Paths"; description = "Library and download root. Use a mounted data disk or share.";
      ojuny.@optionPath@.root = "/var/lib/ojuny/media";

      # @option widget = "text"; label = "Config root"; group = "Paths";
      ojuny.@optionPath@.config_root = "/var/lib/ojuny/media-config";

      # @option widget = "text"; label = "Downloads"; group = "Paths"; description = "Downloads root. qBittorrent writes here.";
      ojuny.@optionPath@.download_root = "/var/lib/ojuny/media/downloads";

      # @option widget = "dropdown"; label = "Exposure"; group = "Media"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Auto-integrate stack"; group = "Integration"; description = "Create root folders, add qBittorrent as the download client, connect Prowlarr and configure Jellyfin/Seerr where possible.";
      ojuny.@optionPath@.integrate = true;

      # @option widget = "list"; label = "Public indexers"; itemLabel = "Indexer"; addLabel = "Add indexer"; group = "Integration"; description = "Prowlarr public indexer definition names. Credential-based indexers stay manual.";
      ojuny.@optionPath@.indexers = [
        "1337x"
        "The Pirate Bay"
        "YTS"
        "EZTV"
        "TorrentGalaxy"
        "LimeTorrents"
        "Internet Archive"
        "Academic Torrents"
        "Nyaa"
      ];

      # @option widget = "text"; label = "Admin password file"; group = "Integration"; advanced = true; description = "File containing MEDIA_ADMIN_PASSWORD.";
      ojuny.@optionPath@.admin_password_file = "/var/lib/ojuny/media/admin.env";

      # @option widget = "switch"; label = "Prowlarr"; group = "Prowlarr";
      ojuny.@optionPath@.prowlarr.enable = false;

      # @option widget = "spin"; label = "Prowlarr port"; group = "Prowlarr"; min = 1; max = 65535;
      ojuny.@optionPath@.prowlarr.port = 9696;

      # @option widget = "text"; label = "Prowlarr subdomain"; group = "Prowlarr";
      ojuny.@optionPath@.prowlarr.host_name = "prowlarr";

      # @option widget = "switch"; label = "Bazarr"; group = "Bazarr";
      ojuny.@optionPath@.bazarr.enable = false;

      # @option widget = "spin"; label = "Bazarr port"; group = "Bazarr"; min = 1; max = 65535;
      ojuny.@optionPath@.bazarr.port = 6767;

      # @option widget = "text"; label = "Bazarr subdomain"; group = "Bazarr";
      ojuny.@optionPath@.bazarr.host_name = "bazarr";
    };
  };
}
