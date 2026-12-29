{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "alerta: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "alerta";
    resolvedOptionPath = if optionPath != null then optionPath else "alerta";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    corsOrigins = if cfg.cors_origins == [ ] then [ "http://${fqdn}" ] else cfg.cors_origins;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Alerta with a PostgreSQL-backed history.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5000;
        description = "Alerta HTTP API and dashboard port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "alerta";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose Alerta directly or through the reverse proxy.";
      };

      log_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/log/alerta";
        description = "Directory for Alerta log files.";
      };

      cors_origins = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Allowed browser origins. An empty list uses the internal Alerta URL.";
      };

      authentication_required = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Require authentication for the Alerta web UI and API.";
      };

      signup_enabled = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow new users to sign up from the Alerta web UI.";
      };

      database_url = lib.mkOption {
        type = lib.types.str;
        default = "postgresql://alerta@/alerta?host=/run/postgresql";
        description = "SQLAlchemy database URL for Alerta.";
      };

      extra_config = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Additional lines appended verbatim to alertad.conf.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Alerta with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "Alerta requires the shared PostgreSQL service to be enabled.";
        }
      ];

      services.postgresql.ensureDatabases = lib.mkAfter [ "alerta" ];
      services.postgresql.ensureUsers = lib.mkAfter [
        {
          name = "alerta";
          ensureDBOwnership = true;
        }
      ];

      services.alerta = {
        enable = true;
        port = cfg.port;
        bind = bind;
        logDir = cfg.log_dir;
        databaseUrl = cfg.database_url;
        databaseName = "alerta";
        corsOrigins = corsOrigins;
        authenticationRequired = cfg.authentication_required;
        signupEnabled = cfg.signup_enabled;
        extraConfig = cfg.extra_config;
      };

      systemd.services.alerta = {
        requires = [ "postgresql.service" ];
        after = [ "postgresql.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Alerta";
        description = "Incident and alert dashboard";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Monitoring";
      };
    };
  }
