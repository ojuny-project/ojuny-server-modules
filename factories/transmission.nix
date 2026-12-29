{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "transmission: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "transmission";
    resolvedOptionPath = if optionPath != null then optionPath else "transmission";
    cfg = config.ojuny.${resolvedOptionPath};
    hasMediaStack = config.ojuny ? media;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Transmission BitTorrent daemon.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9091;
        description = "Transmission RPC and web UI port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "transmission";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN for the Transmission web UI.";
      };

      peer_port = lib.mkOption {
        type = lib.types.port;
        default = 51413;
        description = "BitTorrent peer port.";
      };

      open_peer_ports = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open the TCP and UDP peer port in the firewall.";
      };

      home_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/transmission";
        description = "Transmission configuration and state directory.";
      };

      download_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/downloads";
        description = "Directory where completed torrents are stored.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Transmission requires the reverse proxy to be enabled.";
        }
      ];

      services.transmission = {
        enable = true;
        package = lib.mkDefault pkgs.transmission_4;
        home = cfg.home_dir;
        group = if hasMediaStack then "media" else "transmission";
        downloadDirPermissions = "775";
        openPeerPorts = cfg.open_peer_ports;
        openRPCPort = false;
        settings = {
          rpc-port = cfg.port;
          rpc-bind-address = "127.0.0.1";
          rpc-authentication-required = false;
          rpc-whitelist-enabled = false;
          rpc-host-whitelist-enabled = false;
          peer-port = cfg.peer_port;
          download-dir = cfg.download_dir;
          incomplete-dir = "${cfg.download_dir}/.incomplete";
          incomplete-dir-enabled = true;
          umask = "002";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Transmission";
        description = "Lightweight BitTorrent client";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Media";
      };
    };
  }
