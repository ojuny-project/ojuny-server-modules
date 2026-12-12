{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "office: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "office";
  resolvedOptionPath = if optionPath != null then optionPath else "office";
  cfg = config.ojuny.${resolvedOptionPath};
  serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
  nextcloud = config.ojuny.nextcloud;
  nextcloudHost = "${nextcloud.hostName}.${serviceDomain}";
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Collabora Online for Nextcloud document editing.";
    };

    collabora_port = lib.mkOption {
      type = lib.types.port;
      default = 9980;
      description = "Internal Collabora port.";
    };

    collabora_host_name = lib.mkOption {
      type = lib.types.str;
      default = "collabora";
      description = "Subdomain label for Collabora. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.ojuny.nextcloud.enable;
        message = "Office requires the Nextcloud service to be enabled.";
      }
      {
        assertion = config.ojuny.proxy.enable;
        message = "Office requires the reverse proxy to be enabled.";
      }
    ];

    services.collabora-online = {
      enable = true;
      port = cfg.collabora_port;
      aliasGroups = [
        {
          host = "http://${nextcloudHost}";
          aliases = [ "http://${nextcloudHost}" ];
        }
      ];
      settings.storage.wopi."@allow" = true;
      extraArgs = [
        "--o:ssl.enable=false"
        "--o:ssl.termination=true"
      ];
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Collabora";
      description = "Collabora Online document server";
      port = cfg.collabora_port;
      protocol = "http";
      hostName = cfg.collabora_host_name;
      expose = "proxy";
      dashboard.enable = false;
      health.enable = false;
    };
  };
}
