{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "cross-seed: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "cross-seed";
    resolvedOptionPath = if optionPath != null then optionPath else "cross_seed";
    cfg = config.ojuny.${resolvedOptionPath};
    media = config.ojuny.media or { };
    downloads = media.downloads or { };
    downloadRoot = media.download_root or "/var/lib/ojuny/media/downloads";
    downloadsEnabled = downloads.enable or false;
    downloadsPort = downloads.port or 8080;
    downloadsProfile = downloads.profile_dir or "/var/lib/ojuny/qbittorrent";
    effectiveDataDirs = if cfg.data_dirs != [ ] then cfg.data_dirs else [ downloadRoot ];
    effectiveLinkDirs = if cfg.link_dirs != [ ] then cfg.link_dirs else [ downloadRoot ];
    effectiveTorrentDir =
      if cfg.torrent_dir != null then
        cfg.torrent_dir
      else if downloadsEnabled then
        "${downloadsProfile}/qBittorrent/data/BT_backup"
      else
        null;
    effectiveSettingsFile = if cfg.settings_file != null then cfg.settings_file else null;
    settings = {
      dataDirs = effectiveDataDirs;
      linkDirs = effectiveLinkDirs;
      outputDir = "${cfg.data_dir}/output";
      port = cfg.port;
    }
    // lib.optionalAttrs (effectiveTorrentDir != null) { torrentDir = effectiveTorrentDir; };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run cross-seed to match existing torrents against trackers and clients.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "cross-seed";
        description = "Subdomain label for the cross-seed API. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 2468;
        description = "cross-seed API port.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/cross-seed";
        description = "cross-seed configuration and output directory.";
      };

      data_dirs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Directories searched for matching data. Empty uses the media stack download root.";
      };

      link_dirs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Directories where cross-seed creates links. Empty uses the media stack download root.";
      };

      torrent_dir = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Directory containing torrent files or the qBittorrent BT_backup cache. Empty derives it from media-downloads when enabled.";
      };

      settings_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional JSON settings file for secrets and additional CLI integrations.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "cross-seed requires the reverse proxy to be enabled.";
        }
      ];

      services.cross-seed = {
        enable = true;
        configDir = cfg.data_dir;
        settings = settings;
        settingsFile = effectiveSettingsFile;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "cross-seed";
        description = "Cross-seeding automation";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Media";
        health.enable = false;
      };
    };
  }
