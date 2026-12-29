{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "homebridge: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "homebridge";
    resolvedOptionPath = if optionPath != null then optionPath else "homebridge";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Homebridge as a HomeKit bridge.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8581;
        description = "Homebridge Config UI web port.";
      };

      bridge_port = lib.mkOption {
        type = lib.types.port;
        default = 51826;
        description = "HomeKit bridge HAP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "homebridge";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with the public TLS certificate.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "direct";
        description = "Expose the Homebridge web UI directly or through the reverse proxy.";
      };

      bridge_name = lib.mkOption {
        type = lib.types.str;
        default = "Homebridge";
        description = "HomeKit bridge display name.";
      };

      user_storage_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/homebridge";
        description = "Homebridge configuration and plugin state directory.";
      };

      plugin_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/homebridge/node_modules";
        description = "Homebridge plugin installation directory.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.homebridge.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.homebridge = {
        enable = true;
        openFirewall = true;
        userStoragePath = cfg.user_storage_path;
        pluginPath = cfg.plugin_path;
        settings.bridge = {
          name = cfg.bridge_name;
          port = cfg.bridge_port;
        };
        uiSettings = {
          port = cfg.port;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Homebridge";
        description = "HomeKit bridge for non-HomeKit smart devices";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Home";
        health.path = "/";
      };
    };
  }
