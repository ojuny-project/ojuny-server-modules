{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "hedgedoc: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "hedgedoc";
    resolvedOptionPath = if optionPath != null then optionPath else "hedgedoc";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    useTls = hasPublicHost || (cfg.expose == "proxy" && config.ojuny.proxy.tls);
    domain = if hasPublicHost then cfg.public_host else fqdn;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run HedgeDoc collaborative Markdown editor.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3005;
        description = "HedgeDoc web port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "hedgedoc";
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
        description = "Expose HedgeDoc directly or through the reverse proxy.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow visitors to register new HedgeDoc accounts.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.hedgedoc.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      ojuny = {
        databases.postgresql.databases = lib.mkAfter [ "hedgedoc" ];
      };

      services.hedgedoc = {
        enable = true;
        settings = {
          inherit domain;
          protocolUseSSL = useTls;
          host = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
          port = cfg.port;
          allowRegistration = cfg.allow_registration;
          allowOrigin = [
            fqdn
          ]
          ++ lib.optional hasPublicHost cfg.public_host
          ++ [
            "localhost"
            "127.0.0.1"
          ];
          db = {
            dialect = "postgres";
            host = "/run/postgresql";
            port = config.services.postgresql.settings.port;
            database = "hedgedoc";
            username = "hedgedoc";
            password = "";
          };
        };
      };

      systemd.services.hedgedoc = {
        requires = [ "postgresql.target" ];
        after = [ "postgresql.target" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "HedgeDoc";
        description = "Collaborative Markdown editor";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Office";
        health.path = "/new";
      };
    };
  }
