{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "esphome: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "esphome";
    resolvedOptionPath = if optionPath != null then optionPath else "esphome";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    effectiveEnvironmentFile = if cfg.environment_file != null then cfg.environment_file else null;
    trustedDomains = [
      "${cfg.host_name}.${serviceDomain}"
    ]
    ++ lib.optional (cfg.public_host != null && cfg.public_host != "") cfg.public_host;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the ESPHome Device Builder dashboard and compiler.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "esphome";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 6052;
        description = "ESPHome Device Builder HTTP port.";
      };

      remote_build_port = lib.mkOption {
        type = lib.types.port;
        default = 6055;
        description = "ESPHome remote build server port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the ESPHome dashboard directly or through the reverse proxy.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file for the ESPHome dashboard password.";
      };

      allowed_devices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "char-ttyS"
          "char-ttyUSB"
        ];
        description = "Device nodes ESPHome may access for serial flashing.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.esphome.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.esphome = {
        enable = true;
        address = bindAddress;
        port = cfg.port;
        remoteBuildAddress = bindAddress;
        remoteBuildPort = cfg.remote_build_port;
        openFirewall = cfg.expose == "direct";
        trustedDomains = trustedDomains;
        allowedDevices = cfg.allowed_devices;
        environmentFile = effectiveEnvironmentFile;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "ESPHome";
        description = "ESP device firmware dashboard";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Home";
        health.path = "/";
      };
    };
  }
