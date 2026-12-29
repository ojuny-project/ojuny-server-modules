{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "linkding: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "linkding";
    resolvedOptionPath = if optionPath != null then optionPath else "linkding";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    usePostgres = cfg.database_type == "postgres";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Linkding as a lightweight bookmark manager.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9090;
        description = "Linkding HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "linkding";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Linkding directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/linkding";
        description = "Linkding data directory for the SQLite database, favicons, previews, and assets.";
      };

      database_type = lib.mkOption {
        type = lib.types.enum [
          "sqlite"
          "postgres"
        ];
        default = "sqlite";
        description = "Database backend. PostgreSQL uses the shared PostgreSQL socket.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${cfg.data_dir} 0750 linkding linkding -"
        "d ${cfg.data_dir}/favicons 0750 linkding linkding -"
        "d ${cfg.data_dir}/previews 0750 linkding linkding -"
        "d ${cfg.data_dir}/assets 0750 linkding linkding -"
      ];

      services.postgresql = lib.mkIf (cfg.enable && usePostgres) {
        ensureDatabases = [ "linkding" ];
        ensureUsers = [
          {
            name = "linkding";
            ensureDBOwnership = true;
          }
        ];
      };

      services.linkding = lib.mkIf cfg.enable {
        enable = true;
        dataDir = cfg.data_dir;
        address = bindAddress;
        port = cfg.port;
        openFirewall = false;
        database = lib.mkIf usePostgres {
          type = "postgres";
          host = "/run/postgresql";
          port = 5432;
          name = "linkding";
          user = "linkding";
          createLocally = false;
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Linkding";
        description = "Bookmark manager";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Services";
      };
    };
  }
