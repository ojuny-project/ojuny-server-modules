{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "media-music: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "media-music";
  resolvedOptionPath = if optionPath != null then optionPath else "media.music";
  familyRoot = if optionPath != null then lib.head (lib.splitString "." optionPath) else "media";
  cfg = config.ojuny.${familyRoot}.music;
  media = config.ojuny.${familyRoot};
  configRoot = media.config_root or "/var/lib/ojuny/media-config";
  mediaExpose = media.expose or "proxy";
in
{
  options.ojuny.${familyRoot}.music = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Lidarr.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8686;
      description = "Lidarr port.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "lidarr";
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d ${configRoot}/lidarr 0775 root media -"
    ];

    services.lidarr = {
      enable = true;
      dataDir = "${configRoot}/lidarr";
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
      displayName = "Lidarr";
      description = "Music management";
      port = cfg.port;
      protocol = "http";
      hostName = cfg.host_name;
      expose = mediaExpose;
      dashboard.category = "Media";
    };
  };
}
