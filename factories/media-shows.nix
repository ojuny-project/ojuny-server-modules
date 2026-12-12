{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "media-shows: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "media-shows";
  resolvedOptionPath = if optionPath != null then optionPath else "media.shows";
  familyRoot = if optionPath != null then lib.head (lib.splitString "." optionPath) else "media";
  cfg = config.ojuny.${familyRoot}.shows;
  media = config.ojuny.${familyRoot};
  configRoot = media.config_root or "/var/lib/ojuny/media-config";
  mediaExpose = media.expose or "proxy";
in
{
  options.ojuny.${familyRoot}.shows = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Sonarr.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8989;
      description = "Sonarr port.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "sonarr";
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d ${configRoot}/sonarr 0775 root media -"
    ];

    services.sonarr = {
      enable = true;
      dataDir = "${configRoot}/sonarr";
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
      displayName = "Sonarr";
      description = "TV show management";
      port = cfg.port;
      protocol = "http";
      hostName = cfg.host_name;
      expose = mediaExpose;
      dashboard.category = "Media";
    };
  };
}
