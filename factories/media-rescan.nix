{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "media-rescan: instance must be null for a service module"
else
{ config, lib, pkgs, ... }:
let
  resolvedName = if name != null then name else "media-rescan";
  resolvedOptionPath = if optionPath != null then optionPath else "media.rescan";
  familyRoot = if optionPath != null then lib.head (lib.splitString "." optionPath) else "media";
  cfg = config.ojuny.${familyRoot}.rescan;
  media = config.ojuny.${familyRoot};
  shows = media.shows or { };
  movies = media.movies or { };
  configRoot = media.config_root or "/var/lib/ojuny/media-config";
in
{
  options.ojuny.${familyRoot}.rescan = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Periodically re-search monitored media that is missing but was never queued.";
    };

    interval = lib.mkOption {
      type = lib.types.str;
      default = "6h";
      description = "Delay between rescan passes, in systemd time syntax.";
    };

    max_searches = lib.mkOption {
      type = lib.types.int;
      default = 5;
      description = "Maximum number of searches queued per pass.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.ojuny-media-rescan = {
      description = "Re-search missing media after transient failures";
      after = [
        "sonarr.service"
        "radarr.service"
      ];
      path = [
        pkgs.python3
        pkgs.coreutils
      ];
      environment = {
        SONARR_ENABLE = if (shows.enable or false) then "1" else "0";
        SONARR_PORT = toString (shows.port or 8989);
        SONARR_DATA = "${configRoot}/sonarr";
        RADARR_ENABLE = if (movies.enable or false) then "1" else "0";
        RADARR_PORT = toString (movies.port or 7878);
        RADARR_DATA = "${configRoot}/radarr";
        STATE_FILE = "/var/lib/ojuny/media-rescan-state.json";
        MAX_SEARCHES = toString cfg.max_searches;
      };
      serviceConfig = {
        Type = "oneshot";
        UMask = "0077";
      };
      script = "${pkgs.python3}/bin/python3 ${./media-rescan.py}";
    };

    systemd.timers.ojuny-media-rescan = {
      description = "Periodic rescan of missing media";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "15min";
        OnUnitActiveSec = cfg.interval;
        Persistent = true;
      };
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Media rescan";
      description = "Periodic re-search of missing media";
      port = 0;
      protocol = "tcp";
      hostName = resolvedName;
      expose = "local";
      dashboard.enable = false;
    };
  };
}
