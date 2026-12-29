{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "frigate: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "frigate";
    resolvedOptionPath = if optionPath != null then optionPath else "frigate";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";

    cameraSettings = lib.listToAttrs (
      map (
        camera:
        lib.nameValuePair camera.name {
          ffmpeg.inputs = [
            {
              path = camera.stream_url;
              roles = [ "detect" ] ++ lib.optional camera.record "record";
            }
          ];
          detect.enabled = camera.detect;
          record.enabled = camera.record;
        }
      ) cfg.cameras
    );
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Frigate NVR server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8971;
        description = "Loopback HTTP port for the Frigate web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "frigate";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      mqtt_enabled = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Connect Frigate to an MQTT broker.";
      };

      mqtt_host = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "MQTT broker host.";
      };

      mqtt_port = lib.mkOption {
        type = lib.types.port;
        default = 1883;
        description = "MQTT broker port.";
      };

      cameras = lib.mkOption {
        type = lib.types.listOf (
          lib.types.submodule {
            options = {
              name = lib.mkOption {
                type = lib.types.str;
                default = "";
                description = "Camera name used as the Frigate configuration key.";
              };
              stream_url = lib.mkOption {
                type = lib.types.str;
                default = "";
                description = "RTSP or HTTP stream URL.";
              };
              record = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = "Record segments for this camera.";
              };
              detect = lib.mkOption {
                type = lib.types.bool;
                default = true;
                description = "Run object detection on this camera stream.";
              };
            };
          }
        );
        default = [ ];
        description = "Cameras monitored by Frigate.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.cameras != [ ];
          message = "ojuny.${resolvedOptionPath}.cameras must contain at least one camera before Frigate can be enabled.";
        }
        {
          assertion =
            lib.length (lib.unique (map (camera: camera.name) cfg.cameras)) == lib.length cfg.cameras;
          message = "ojuny.${resolvedOptionPath}.cameras names must be unique.";
        }
        {
          assertion = lib.all (camera: camera.name != "" && camera.stream_url != "") cfg.cameras;
          message = "Every Frigate camera needs a name and a stream_url.";
        }
        {
          assertion = cfg.public_host == null || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.public_host requires the reverse proxy to be enabled.";
        }
      ];

      services.frigate = {
        enable = true;
        hostname = fqdn;
        settings = {
          cameras = cameraSettings;
          mqtt = {
            enabled = cfg.mqtt_enabled;
            host = cfg.mqtt_host;
            port = cfg.mqtt_port;
          };
        };
      };

      services.nginx.virtualHosts.${fqdn}.listen = lib.mkForce [
        {
          addr = "127.0.0.1";
          port = cfg.port;
          ssl = false;
        }
      ];

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Frigate";
        description = "NVR object detection server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Video";
        health.path = "/";
      };
    };
  }
