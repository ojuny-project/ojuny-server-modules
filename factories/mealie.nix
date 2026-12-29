{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "mealie: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "mealie";
    resolvedOptionPath = if optionPath != null then optionPath else "mealie";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    baseUrl =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Mealie recipe manager and meal planner.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "recipes";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "Mealie HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Mealie directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      allow_signup = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow new users to create their own Mealie account.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "mealie";
        description = "PostgreSQL database name.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "mealie";
        description = "PostgreSQL role owning the Mealie database.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.mealie.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "mealie requires the shared PostgreSQL service to be enabled.";
        }
      ];

      services.postgresql = {
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_user;
            ensureDBOwnership = true;
          }
        ];
      };

      services.mealie = {
        enable = true;
        listenAddress = bindAddress;
        port = cfg.port;
        openFirewall = false;
        database.createLocally = false;
        settings = {
          ALLOW_SIGNUP = lib.boolToString cfg.allow_signup;
          BASE_URL = baseUrl;
          DB_ENGINE = "postgres";
          POSTGRES_URL_OVERRIDE = "postgresql://${cfg.database_user}@/${cfg.database_name}?host=/run/postgresql";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Mealie";
        description = "Recipe manager and meal planner";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
      };
    };
  }
