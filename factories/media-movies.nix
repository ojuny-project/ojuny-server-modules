{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "media-movies: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "media-movies";
  resolvedOptionPath = if optionPath != null then optionPath else "media.movies";
  familyRoot = if optionPath != null then lib.head (lib.splitString "." optionPath) else "media";
  cfg = config.ojuny.${familyRoot}.movies;
  media = config.ojuny.${familyRoot};
  configRoot = media.config_root or "/var/lib/ojuny/media-config";
  mediaExpose = media.expose or "proxy";
in
{
  options.ojuny.${familyRoot}.movies = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Radarr.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 7878;
      description = "Radarr port.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "radarr";
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d ${configRoot}/radarr 0775 root media -"
    ];

    services.radarr = {
      enable = true;
      dataDir = "${configRoot}/radarr";
      group = "media";
      openFirewall = false;
      settings.server.port = cfg.port;
      settings.auth = {
        method = "External";
        required = "DisabledForLocalAddresses";
      };
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Radarr";
      description = "Movie management";
      port = cfg.port;
      protocol = "http";
      hostName = cfg.host_name;
      expose = mediaExpose;
      dashboard.category = "Media";
    };
  };
}
