{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "syncthing: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "syncthing";
    resolvedOptionPath = if optionPath != null then optionPath else "syncthing";
    cfg = config.ojuny.${resolvedOptionPath};
    guiBind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Syncthing continuous file synchronization daemon.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8384;
        description = "Syncthing web UI port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "syncthing";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the Syncthing web UI directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/syncthing";
        description = "Syncthing home and configuration directory.";
      };

      gui_password_file = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional file containing the Syncthing web UI password.";
      };

      open_ports = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open the Syncthing transfer and discovery ports in the firewall.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.syncthing.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.syncthing = {
        enable = true;
        dataDir = cfg.data_dir;
        guiAddress = "${guiBind}:${toString cfg.port}";
        guiPasswordFile = cfg.gui_password_file;
        openDefaultPorts = cfg.open_ports;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Syncthing";
        description = "Continuous file synchronization";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Files";
      };
    };
  }
