{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "media-stack: instance must be null for a service module"
else
{ config, lib, pkgs, ... }:
let
  resolvedName = if name != null then name else "media-stack";
  resolvedOptionPath = if optionPath != null then optionPath else "media";
  familyRoot = if optionPath != null then lib.head (lib.splitString "." optionPath) else "media";
  cfg = config.ojuny.${familyRoot};

  downloads = cfg.downloads or { };
  movies = cfg.movies or { };
  shows = cfg.shows or { };
  music = cfg.music or { };
  jellyfin = cfg.jellyfin or { };
  seerr = (cfg.jellyfin or { }).seerr or { };

  prowlarrService = "${resolvedName}-prowlarr";
  bazarrService = "${resolvedName}-bazarr";

  downloadsEnabled = downloads.enable or false;
  moviesEnabled = movies.enable or false;
  showsEnabled = shows.enable or false;
  musicEnabled = music.enable or false;
  jellyfinEnabled = jellyfin.enable or false;
  seerrEnabled = seerr.enable or false;

  downloadsPort = downloads.port or 8080;
  downloadsPasswordFile = downloads.password_file or "/var/lib/ojuny/qbittorrent/admin.env";
  moviesPort = movies.port or 7878;
  showsPort = shows.port or 8989;
  musicPort = music.port or 8686;
  jellyfinHostName = jellyfin.host_name or "jellyfin";
  seerrPort = seerr.port or 5056;
in
{
  options.ojuny.${familyRoot} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run the shared media stack services.";
    };

    root = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/ojuny/media";
      description = "Media library and download root. Point this at a mounted data disk or share.";
    };

    config_root = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/ojuny/media-config";
      description = "Service configuration and metadata root.";
    };

    download_root = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/ojuny/media/downloads";
      description = "Downloads root.";
    };

    expose = lib.mkOption {
      type = lib.types.enum [
        "direct"
        "proxy"
      ];
      default = "proxy";
      description = "Expose media services directly or through the reverse proxy.";
    };

    integrate = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Provision the media stack through the service APIs.";
    };

    indexers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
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
      description = "Public Prowlarr indexers to add. Credential-based indexers stay manual.";
    };

    admin_password_file = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/ojuny/media/admin.env";
      description = "File containing MEDIA_ADMIN_PASSWORD.";
    };

    prowlarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Prowlarr.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9696;
        description = "Prowlarr port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "prowlarr";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };
    };

    bazarr = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Bazarr.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 6767;
        description = "Bazarr port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "bazarr";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };
    };
  };

  config = lib.mkMerge [
    {
      users.groups.media = { };

      systemd.tmpfiles.rules = [
        "d ${cfg.root} 0775 root media -"
        "d ${cfg.download_root} 0775 root media -"
        "d ${cfg.config_root} 0775 root media -"
        "d ${cfg.root}/movies 0775 root media -"
        "d ${cfg.root}/tv 0775 root media -"
        "d ${cfg.root}/music 0775 root media -"
      ];

      users.users = lib.mkMerge [
        (lib.mkIf moviesEnabled { radarr.extraGroups = [ "media" ]; })
        (lib.mkIf showsEnabled { sonarr.extraGroups = [ "media" ]; })
        (lib.mkIf musicEnabled { lidarr.extraGroups = [ "media" ]; })
        (lib.mkIf downloadsEnabled { qbittorrent.extraGroups = [ "media" ]; })
        (lib.mkIf jellyfinEnabled { jellyfin.extraGroups = [ "media" ]; })
      ];
    }

    (lib.mkIf cfg.enable {
      services.prowlarr = lib.mkIf cfg.prowlarr.enable {
      enable = true;
      dataDir = "${cfg.config_root}/prowlarr";
      openFirewall = false;
      settings.server.port = cfg.prowlarr.port;
      settings.auth = {
        method = "External";
        required = "DisabledForLocalAddresses";
      };
    };

    services.bazarr = lib.mkIf cfg.bazarr.enable {
      enable = true;
      dataDir = "${cfg.config_root}/bazarr";
      group = "media";
      openFirewall = false;
      settings.general.port = cfg.bazarr.port;
      settings.auth.type = "None";
    };

    ojuny.services.${prowlarrService} = lib.mkIf cfg.prowlarr.enable {
      enable = true;
      displayName = "Prowlarr";
      description = "Indexer manager";
      port = cfg.prowlarr.port;
      protocol = "http";
      hostName = cfg.prowlarr.host_name;
      expose = cfg.expose;
      dashboard.category = "Media";
    };

    ojuny.services.${bazarrService} = lib.mkIf cfg.bazarr.enable {
      enable = true;
      displayName = "Bazarr";
      description = "Subtitle manager";
      port = cfg.bazarr.port;
      protocol = "http";
      hostName = cfg.bazarr.host_name;
      expose = cfg.expose;
      dashboard.category = "Media";
    };

    systemd.services.ojuny-media-secrets = lib.mkIf cfg.integrate {
      description = "Generate the media admin password";
      wantedBy = [ "multi-user.target" ];
      before = [ "ojuny-media-provision.service" ];
      path = [
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.openssl
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = false;
        UMask = "0077";
      };
      script = ''
        set -eu
        file=${lib.escapeShellArg cfg.admin_password_file}
        dir="$(dirname "$file")"
        if [ ! -d "$dir" ]; then
          install -d -m 0755 "$dir"
        fi
        touch "$file"
        chmod 0600 "$file"
        if ! grep -q '^MEDIA_ADMIN_PASSWORD=' "$file"; then
          printf 'MEDIA_ADMIN_PASSWORD=%s\n' "$(openssl rand -hex 16)" >> "$file"
        fi
      '';
    };

    systemd.services.ojuny-media-provision = lib.mkIf cfg.integrate {
      description = "Provision the media stack";
      wantedBy = [ "multi-user.target" ];
      requires = [ "ojuny-media-secrets.service" ];
      after = [
        "ojuny-media-secrets.service"
        "qbittorrent.service"
        "prowlarr.service"
        "radarr.service"
        "sonarr.service"
        "lidarr.service"
        "jellyfin.service"
        "docker-seerr.service"
        "caddy.service"
      ];
      path = [
        pkgs.coreutils
        pkgs.curl
        pkgs.jq
        pkgs.python3
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      environment = {
        MEDIA_ROOT = cfg.root;
        MEDIA_PASSWORD_FILE = cfg.admin_password_file;
        INDEXERS = lib.concatStringsSep "," cfg.indexers;
        QBIT_ENABLE = if downloadsEnabled then "1" else "0";
        QBIT_PORT = toString downloadsPort;
        QBIT_PASSWORD_FILE = downloadsPasswordFile;
        PROWLARR_ENABLE = if cfg.prowlarr.enable then "1" else "0";
        PROWLARR_PORT = toString cfg.prowlarr.port;
        PROWLARR_DATA = "${cfg.config_root}/prowlarr";
        RADARR_ENABLE = if moviesEnabled then "1" else "0";
        RADARR_PORT = toString moviesPort;
        RADARR_DATA = "${cfg.config_root}/radarr";
        SONARR_ENABLE = if showsEnabled then "1" else "0";
        SONARR_PORT = toString showsPort;
        SONARR_DATA = "${cfg.config_root}/sonarr";
        LIDARR_ENABLE = if musicEnabled then "1" else "0";
        LIDARR_PORT = toString musicPort;
        LIDARR_DATA = "${cfg.config_root}/lidarr";
        JELLYFIN_ENABLE = if jellyfinEnabled then "1" else "0";
        JELLYFIN_PORT = "8096";
        JELLYFIN_BOOTSTRAP_MARKER = "/var/lib/ojuny/jellyfin-bootstrap-complete";
        JELLYFIN_CONFIG_DIR = "${cfg.config_root}/jellyfin/config";
        JELLYFIN_DATA_DIR = "${cfg.config_root}/jellyfin/data/data";
        SYSTEMCTL = "${pkgs.systemd}/bin/systemctl";
        SEERR_ENABLE = if seerrEnabled then "1" else "0";
        SEERR_PORT = toString seerrPort;
        SEERR_CONFIG_DIR = "${cfg.config_root}/seerr";
        SEERR_JELLYFIN_HOST =
          if cfg.expose == "proxy" then
            "${jellyfinHostName}.${config.networking.hostName}.${config.ojuny.domain}"
          else
            "172.17.0.1";
        SEERR_JELLYFIN_PORT = if cfg.expose == "proxy" then "80" else "8096";
        SEERR_RADARR_HOST =
          if cfg.expose == "proxy" then
            "${movies.host_name or "radarr"}.${config.networking.hostName}.${config.ojuny.domain}"
          else
            "172.17.0.1";
        SEERR_RADARR_PORT = if cfg.expose == "proxy" then "80" else toString moviesPort;
        SEERR_SONARR_HOST =
          if cfg.expose == "proxy" then
            "${shows.host_name or "sonarr"}.${config.networking.hostName}.${config.ojuny.domain}"
          else
            "172.17.0.1";
        SEERR_SONARR_PORT = if cfg.expose == "proxy" then "80" else toString showsPort;
      };
      script = "${pkgs.python3}/bin/python3 ${./media-provision.py}";
    };
    })
  ];
}
