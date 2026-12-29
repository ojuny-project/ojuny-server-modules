{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "filebrowser: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "filebrowser";
    resolvedOptionPath = if optionPath != null then optionPath else "filebrowser";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run FileBrowser as a web file manager.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8090;
        description = "HTTP port for the FileBrowser web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "filebrowser";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose FileBrowser directly or through the reverse proxy.";
      };

      root_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/filebrowser/files";
        description = "Directory managed by FileBrowser.";
      };

      database_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/filebrowser/database.db";
        description = "Path to the FileBrowser bolt database.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.filebrowser = {
        enable = true;
        openFirewall = false;
        settings = {
          address = bindAddress;
          port = cfg.port;
          root = cfg.root_dir;
          database = cfg.database_file;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "FileBrowser";
        description = "Web file manager";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Files";
        health.path = "/health";
      };
    };
  }
