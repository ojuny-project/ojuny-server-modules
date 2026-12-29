{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gonic: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gonic";
    resolvedOptionPath = if optionPath != null then optionPath else "gonic";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Gonic Subsonic-compatible music server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 4747;
        description = "Gonic HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "gonic";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Gonic directly or through the reverse proxy.";
      };

      music_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/music";
        description = "Music library directory. Defaults to the media-stack music library.";
      };

      podcast_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/podcasts";
        description = "Podcast directory.";
      };

      playlists_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/gonic/playlists";
        description = "Playlist directory.";
      };

      cache_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/gonic/cache";
        description = "Transcoding and scan cache directory.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.gonic.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${cfg.music_dir} 0755 root root -"
        "d ${cfg.podcast_dir} 0755 root root -"
        "d ${cfg.playlists_dir} 0755 root root -"
        "d ${cfg.cache_dir} 0755 root root -"
      ];

      services.gonic = {
        enable = true;
        settings = {
          "listen-addr" = "${listenAddress}:${toString cfg.port}";
          "music-path" = [ cfg.music_dir ];
          "podcast-path" = cfg.podcast_dir;
          "playlists-path" = cfg.playlists_dir;
          "cache-path" = cfg.cache_dir;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Gonic";
        description = "Subsonic-compatible music server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Media";
        health.path = "/";
      };
    };
  }
