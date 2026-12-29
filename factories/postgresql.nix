{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "postgresql: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "postgresql";
    resolvedOptionPath = if optionPath != null then optionPath else "postgresql";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared PostgreSQL database host.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5432;
        description = "PostgreSQL listener port.";
      };

      listen_addresses = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Addresses PostgreSQL listens on. Use * to accept remote connections.";
      };

      databases = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "PostgreSQL databases to create. Each database creates a same-name owner role.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = map (database: {
        assertion = lib.trim database != "";
        message = "PostgreSQL database names must not be empty.";
      }) cfg.databases;

      services.postgresql = {
        enable = true;
        settings = lib.mkMerge [
          {
            port = cfg.port;
            max_connections = 200;
          }
          (lib.mkIf (cfg.listen_addresses != "127.0.0.1" && cfg.listen_addresses != "localhost") {
            listen_addresses = lib.mkForce cfg.listen_addresses;
          })
        ];
        ensureDatabases = cfg.databases;
        ensureUsers = map (database: {
          name = database;
          ensureDBOwnership = true;
        }) cfg.databases;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "PostgreSQL";
        description = "Shared PostgreSQL database host";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
