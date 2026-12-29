{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "resilio-sync: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "resilio-sync";
    resolvedOptionPath = if optionPath != null then optionPath else "resilio_sync";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Resilio Sync daemon and web UI.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "resilio";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "Resilio Sync web UI port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the web UI directly or through the reverse proxy.";
      };

      storage_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/resilio-sync";
        description = "Resilio Sync database and configuration directory.";
      };

      directory_root = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/sync";
        description = "Default root directory for sync folders.";
      };

      listening_port = lib.mkOption {
        type = lib.types.port;
        default = 0;
        description = "Peer sync listening port. Zero chooses a random port.";
      };

      device_name = lib.mkOption {
        type = lib.types.str;
        default = "resilio";
        description = "Display name of this Resilio Sync device.";
      };

      enable_webui = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable the Resilio Sync web UI.";
      };

      check_for_updates = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Check for application updates. Disabled because the Nix package is managed declaratively.";
      };

      use_upnp = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable UPnP port mapping.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${cfg.directory_root} 0775 rslsync rslsync -"
      ];

      services.resilio = {
        enable = true;
        deviceName = cfg.device_name;
        listeningPort = cfg.listening_port;
        checkForUpdates = cfg.check_for_updates;
        useUpnp = cfg.use_upnp;
        httpListenAddr = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
        httpListenPort = cfg.port;
        enableWebUI = cfg.enable_webui;
        storagePath = cfg.storage_path;
        directoryRoot = cfg.directory_root;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Resilio Sync";
        description = "Continuous file synchronization";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
