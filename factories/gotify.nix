{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gotify: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gotify";
    resolvedOptionPath = if optionPath != null then optionPath else "gotify";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Gotify push notification server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
        description = "Gotify web and API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "gotify";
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
        description = "Expose Gotify directly or through the reverse proxy.";
      };

      state_directory_name = lib.mkOption {
        type = lib.types.str;
        default = "gotify-server";
        description = "Directory name below /var/lib used for the Gotify database.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.gotify.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.gotify = {
        enable = true;
        stateDirectoryName = cfg.state_directory_name;
        environment = {
          GOTIFY_SERVER_PORT = cfg.port;
          GOTIFY_SERVER_LISTENADDR = listenAddress;
          GOTIFY_DATABASE_DIALECT = "sqlite3";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Gotify";
        description = "Self-hosted push notification server";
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
