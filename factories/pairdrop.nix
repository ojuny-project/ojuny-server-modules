{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "pairdrop: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "pairdrop";
    resolvedOptionPath = if optionPath != null then optionPath else "pairdrop";
    cfg = config.ojuny.${resolvedOptionPath};
    iceServers =
      lib.optional (cfg.stun_url != "") { urls = cfg.stun_url; }
      ++ lib.optional (cfg.turn_url != "") (
        {
          urls = cfg.turn_url;
        }
        // lib.optionalAttrs (cfg.turn_username != "") { username = cfg.turn_username; }
        // lib.optionalAttrs (cfg.turn_credential != "") { credential = cfg.turn_credential; }
      );
    rtcConfig =
      if iceServers == [ ] then
        null
      else
        {
          sdpSemantics = "unified-plan";
          inherit iceServers;
        };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run PairDrop for local WebRTC file transfer.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3010;
        description = "PairDrop HTTP and WebSocket port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "pairdrop";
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
        description = "Expose PairDrop directly or through the reverse proxy.";
      };

      stun_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional STUN URL for ICE traversal.";
      };

      turn_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional TURN URL from the coturn module for relayed transfers.";
      };

      turn_username = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Username for the TURN server.";
      };

      turn_credential = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Credential for the TURN server.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.pairdrop.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.pairdrop = {
        enable = true;
        port = cfg.port;
        rtcConfig = rtcConfig;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "PairDrop";
        description = "Local WebRTC file transfer";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Files";
        health.path = "/";
      };
    };
  }
