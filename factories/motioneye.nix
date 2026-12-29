{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "motioneye: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "motioneye";
    resolvedOptionPath = if optionPath != null then optionPath else "motioneye";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run motionEye camera web UI and recorder.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8765;
        description = "motionEye web UI port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "motioneye";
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
        default = "proxy";
        description = "Expose the motionEye web UI directly or through the reverse proxy.";
      };

      media_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/motioneye/media";
        description = "Directory for recorded motionEye media.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.motioneye.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.motioneye = {
        enable = true;
        settings = {
          listen = listenAddress;
          port = toString cfg.port;
          media_path = cfg.media_path;
          trusted_proxies = "127.0.0.1";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "motionEye";
        description = "Motion camera web UI and recorder";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Cameras";
      };
    };
  }
