{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "plex: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "plex";
    resolvedOptionPath = if optionPath != null then optionPath else "plex";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Plex Media Server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "plex";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "direct";
        description = "Expose Plex directly on the client ports or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/plex";
        description = "Plex database, metadata and configuration directory.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open the Plex direct client TCP and UDP ports in the firewall.";
      };

      claim_token_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file containing PLEX_CLAIM=claim-... to claim the server to a Plex account.";
      };

      acceleration_devices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "*" ];
        description = "Device paths available for hardware transcoding. The default allows all devices.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.media = { };
      users.users.plex.extraGroups = [ "media" ];

      services.plex = {
        enable = true;
        dataDir = cfg.data_dir;
        openFirewall = cfg.open_firewall;
        accelerationDevices = cfg.acceleration_devices;
      };

      systemd.services.plex.serviceConfig.EnvironmentFile = lib.optional (
        cfg.claim_token_file != null
      ) cfg.claim_token_file;

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Plex";
        description = "Media server with Plex account authentication";
        port = 32400;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Media";
        health.path = "/identity";
      };
    };
  }
