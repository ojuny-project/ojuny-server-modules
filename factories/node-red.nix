{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "node-red: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "node-red";
    resolvedOptionPath = if optionPath != null then optionPath else "node_red";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Node-RED visual flow automation.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 1880;
        description = "Node-RED editor and HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "node-red";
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
        description = "Expose Node-RED directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/node-red";
        description = "Node-RED user directory for flows, credentials and nodes.";
      };

      safe = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Start Node-RED in safe mode.";
      };

      with_npm_and_gcc = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Give Node-RED access to npm and gcc at runtime to install palette nodes.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.node_red.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0700 node-red node-red -"
      ];

      services.node-red = {
        enable = true;
        port = cfg.port;
        userDir = cfg.data_dir;
        openFirewall = false;
        safe = cfg.safe;
        withNpmAndGcc = cfg.with_npm_and_gcc;
        define.uiHost = listenAddress;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Node-RED";
        description = "Visual flow automation";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Automation";
      };
    };
  }
