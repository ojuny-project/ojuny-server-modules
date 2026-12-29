{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "mariadb: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "mariadb";
    resolvedOptionPath = if optionPath != null then optionPath else "mariadb";
    cfg = config.ojuny.${resolvedOptionPath};

    mariadbUsers = map (database: {
      name = database;
      ensurePermissions = {
        "${database}.*" = "ALL PRIVILEGES";
      };
    }) cfg.databases;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared MariaDB database host.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3306;
        description = "MariaDB listener port.";
      };

      databases = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "MariaDB databases to create. Each database creates a same-name user with full privileges.";
      };
    };

    config = {
      assertions =
        lib.optional cfg.enable {
          assertion = lib.length (lib.unique cfg.databases) == lib.length cfg.databases;
          message = "ojuny.${resolvedOptionPath}.databases must not contain duplicates.";
        }
        ++ map (database: {
          assertion = database != "";
          message = "MariaDB database names must not be empty.";
        }) cfg.databases;

      services.mysql = lib.mkIf cfg.enable {
        enable = true;
        package = pkgs.mariadb;
        settings.mysqld.port = cfg.port;
        ensureDatabases = cfg.databases;
        ensureUsers = mariadbUsers;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "MariaDB";
        description = "Shared MariaDB database host";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
