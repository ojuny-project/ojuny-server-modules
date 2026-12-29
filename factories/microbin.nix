{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "microbin: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "microbin";
    resolvedOptionPath = if optionPath != null then optionPath else "microbin";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the MicroBin pastebin and file sharing service.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "paste";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "MicroBin HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose MicroBin directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      password_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file containing MicroBin basic-auth, admin or uploader passwords.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.microbin.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.microbin = {
        enable = true;
        passwordFile = cfg.password_file;
        settings = {
          MICROBIN_BIND = bindAddress;
          MICROBIN_PORT = cfg.port;
          MICROBIN_DISABLE_TELEMETRY = true;
          MICROBIN_LIST_SERVER = false;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "MicroBin";
        description = "Pastebin and file sharing service";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
      };
    };
  }
