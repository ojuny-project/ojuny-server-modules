{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gokapi: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gokapi";
    resolvedOptionPath = if optionPath != null then optionPath else "gokapi";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Gokapi expiring file sharing.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8083;
        description = "Gokapi web interface port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "gokapi";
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
        default = "proxy";
        description = "Expose Gokapi directly or through the reverse proxy.";
      };

      mutable_settings = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow changes made in the Gokapi admin UI to persist across restarts.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.gokapi.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.gokapi = {
        enable = true;
        mutableSettings = cfg.mutable_settings;
        environment = {
          GOKAPI_PORT = cfg.port;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Gokapi";
        description = "Expiring file sharing server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
