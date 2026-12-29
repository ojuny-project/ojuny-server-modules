{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "go2rtc: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "go2rtc";
    resolvedOptionPath = if optionPath != null then optionPath else "go2rtc";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the go2rtc camera stream gateway.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 1984;
        description = "go2rtc API and WebRTC listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "go2rtc";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the go2rtc web API directly or through the reverse proxy.";
      };

      streams = lib.mkOption {
        type = lib.types.attrsOf (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
        default = { };
        description = "Camera stream definitions keyed by stream name, matching the go2rtc streams configuration.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.go2rtc.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.go2rtc = {
        enable = true;
        settings = {
          api.listen = "${listenAddress}:${toString cfg.port}";
          streams = cfg.streams;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "go2rtc";
        description = "RTSP and WebRTC camera stream gateway";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Home";
        health.path = "/";
      };
    };
  }
