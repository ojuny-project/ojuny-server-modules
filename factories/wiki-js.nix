{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "wiki-js: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "wiki-js";
    resolvedOptionPath = if optionPath != null then optionPath else "wiki_js";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Wiki.js wiki server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3006;
        description = "Wiki.js web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "wiki";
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
        description = "Expose Wiki.js directly or through the reverse proxy.";
      };

      database = lib.mkOption {
        type = lib.types.str;
        default = "wiki";
        description = "PostgreSQL database and role name used by Wiki.js.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "error"
          "warn"
          "info"
          "verbose"
          "debug"
          "silly"
        ];
        default = "info";
        description = "Wiki.js log level.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file providing secrets referenced from the Wiki.js configuration.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = !cfg.enable || (builtins.match "[a-z][a-z0-9_]*" cfg.database != null);
          message = "ojuny.${resolvedOptionPath}.database must match [a-z][a-z0-9_]*.";
        }
      ];

      services.postgresql = lib.mkIf cfg.enable {
        enable = true;
        ensureDatabases = [ cfg.database ];
        ensureUsers = [
          {
            name = cfg.database;
            ensureDBOwnership = true;
          }
        ];
      };

      services.wiki-js = lib.mkIf cfg.enable {
        enable = true;
        environmentFile = cfg.environment_file;
        settings = {
          port = cfg.port;
          bindIP = bindAddress;
          db = {
            type = "postgres";
            host = "/run/postgresql";
            db = cfg.database;
            user = cfg.database;
          };
          logLevel = cfg.log_level;
          offline = false;
        };
      };

      systemd.services.wiki-js = lib.mkIf cfg.enable {
        requires = [ "postgresql.target" ];
        after = [
          "postgresql.target"
          "postgresql.service"
        ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Wiki.js";
        description = "Wiki server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
