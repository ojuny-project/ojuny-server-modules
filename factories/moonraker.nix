{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "moonraker: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "moonraker";
    resolvedOptionPath = if optionPath != null then optionPath else "moonraker";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Moonraker API server for Klipper.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "moonraker";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7125;
        description = "Moonraker HTTP and websocket port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Moonraker directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      allow_system_control = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow Moonraker to manage systemd services, reboot and shut down the host.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/moonraker";
        description = "Moonraker state and client-writable configuration directory.";
      };

      trusted_clients = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "127.0.0.1"
          "::1"
          "10.0.0.0/8"
          "172.16.0.0/12"
          "192.168.0.0/16"
        ];
        description = "Client addresses or CIDR ranges allowed to access the API without login.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.services.klipper.enable;
          message = "moonraker requires the Klipper service to be enabled.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.moonraker.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.moonraker = {
        enable = true;
        address = bindAddress;
        port = cfg.port;
        stateDir = cfg.state_dir;
        allowSystemControl = cfg.allow_system_control;
        settings = {
          authorization.trusted_clients = cfg.trusted_clients;
          update_manager.enable_system_updates = false;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Moonraker";
        description = "Klipper API and websocket server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/server/info";
      };
    };
  }
