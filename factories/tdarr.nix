{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "tdarr: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "tdarr";
    resolvedOptionPath = if optionPath != null then optionPath else "tdarr";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Tdarr server and local transcoding node.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8265;
        description = "Tdarr web UI port.";
      };

      api_port = lib.mkOption {
        type = lib.types.port;
        default = 8266;
        description = "Tdarr server API and node communication port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "tdarr";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the Tdarr web UI directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/tdarr";
        description = "Tdarr server and node data directory.";
      };

      library_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media";
        description = "Media library directory accessible to the Tdarr node.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.tdarr.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.tdarr = {
        enable = true;
        dataDir = cfg.data_dir;
        libraryDir = [ cfg.library_dir ];
        server = {
          enable = true;
          serverPort = cfg.api_port;
          webUIPort = cfg.port;
        };
        nodes.main = {
          enable = true;
          name = "${config.networking.hostName}-tdarr";
          serverURL = "http://127.0.0.1:${toString cfg.api_port}";
          serverIP = "127.0.0.1";
          serverPort = cfg.api_port;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Tdarr";
        description = "Distributed media transcoding";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Media";
      };
    };
  }
