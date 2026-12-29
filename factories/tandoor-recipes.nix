{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "tandoor-recipes: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "tandoor-recipes";
    resolvedOptionPath = if optionPath != null then optionPath else "tandoor_recipes";
    cfg = config.ojuny.${resolvedOptionPath};
    fqdn = "${cfg.host_name}.${config.networking.hostName}.${config.ojuny.domain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Tandoor Recipes with the shared PostgreSQL database.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
        description = "Tandoor Recipes HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "tandoor";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Tandoor Recipes directly or through the reverse proxy.";
      };

      database_host = lib.mkOption {
        type = lib.types.str;
        default = "/run/postgresql";
        description = "PostgreSQL host. Use /run/postgresql for the local shared socket.";
      };

      database_port = lib.mkOption {
        type = lib.types.port;
        default = 5432;
        description = "PostgreSQL port.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "tandoor_recipes";
        description = "PostgreSQL database and role name.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.tandoor_recipes.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.postgresql = {
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_name;
            ensureDBOwnership = true;
          }
        ];
      };

      services.tandoor-recipes = {
        enable = true;
        address = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
        port = cfg.port;
        database.createLocally = false;
        extraConfig = {
          DB_ENGINE = "django.db.backends.postgresql";
          POSTGRES_HOST = cfg.database_host;
          POSTGRES_PORT = toString cfg.database_port;
          POSTGRES_USER = cfg.database_name;
          POSTGRES_DB = cfg.database_name;
          ALLOWED_HOSTS = "${fqdn},localhost,127.0.0.1";
          MEDIA_ROOT = "/var/lib/tandoor-recipes/media";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Tandoor Recipes";
        description = "Recipe manager and meal planner";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Recipes";
      };
    };
  }
