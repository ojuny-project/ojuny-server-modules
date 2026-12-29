{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "nextcloud-notify-push: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "nextcloud-notify-push";
    resolvedOptionPath = if optionPath != null then optionPath else "nextcloud_notify_push";
    cfg = config.ojuny.${resolvedOptionPath};
    nextcloud = config.ojuny.nextcloud;
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    hasPublicHost = nextcloud.public_host != null && nextcloud.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${nextcloud.public_host}"
      else
        "http://${nextcloud.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Nextcloud notify_push push notification backend.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "error"
          "warn"
          "info"
          "debug"
          "trace"
        ];
        default = "info";
        description = "notify_push log level.";
      };

      bend_domain_to_localhost = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Resolve the Nextcloud host name to localhost for the notify_push backend.";
      };

      nextcloud_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional override for the Nextcloud URL used by notify_push. Empty derives it from the nextcloud module.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = nextcloud.enable;
          message = "Nextcloud notify_push requires the Nextcloud service to be enabled.";
        }
        {
          assertion = config.ojuny.proxy.enable;
          message = "Nextcloud notify_push requires the reverse proxy to be enabled.";
        }
      ];

      services.nextcloud.notify_push = {
        enable = true;
        logLevel = cfg.log_level;
        bendDomainToLocalhost = cfg.bend_domain_to_localhost;
        nextcloudUrl = if cfg.nextcloud_url != "" then cfg.nextcloud_url else baseUrl;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Nextcloud notify_push";
        description = "Push notification backend for Nextcloud";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
