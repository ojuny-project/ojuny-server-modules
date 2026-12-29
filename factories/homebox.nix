{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "homebox: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "homebox";
    resolvedOptionPath = if optionPath != null then optionPath else "homebox";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Homebox household inventory manager.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7745;
        description = "Homebox web port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "homebox";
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
        description = "Expose Homebox directly or through the reverse proxy.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow visitors to register new Homebox accounts.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.homebox.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      ojuny = {
        databases.postgresql.databases = lib.mkAfter [ "homebox" ];
      };

      services.homebox = {
        enable = true;
        settings = {
          HBOX_WEB_PORT = toString cfg.port;
          HBOX_WEB_HOST = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
          HBOX_DATABASE_DRIVER = "postgres";
          HBOX_DATABASE_HOST = "/run/postgresql";
          HBOX_DATABASE_PORT = toString config.services.postgresql.settings.port;
          HBOX_DATABASE_USERNAME = "homebox";
          HBOX_DATABASE_DATABASE = "homebox";
          HBOX_OPTIONS_ALLOW_REGISTRATION = lib.boolToString cfg.allow_registration;
          HBOX_OPTIONS_GITHUB_RELEASE_CHECK = "false";
          HBOX_MODE = "production";
        };
      };

      systemd.services.homebox = {
        requires = [ "postgresql.target" ];
        after = [ "postgresql.target" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Homebox";
        description = "Household inventory manager";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Home";
        health.path = "/api/v1/status";
      };
    };
  }
