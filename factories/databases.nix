{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "databases: instance must be null for a service module"
else
{ config, lib, pkgs, ... }:
let
  resolvedName = if name != null then name else "databases";
  resolvedOptionPath = if optionPath != null then optionPath else "databases";
  cfg = config.ojuny.${resolvedOptionPath};

  postgresqlUsers = map (database: {
    name = database;
    ensureDBOwnership = true;
  }) cfg.postgresql.databases;

  mysqlUsers = map (database: {
    name = database;
    ensurePermissions = {
      "${database}.*" = "ALL PRIVILEGES";
    };
  }) cfg.mysql.databases;
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run the shared PostgreSQL and MariaDB instances.";
    };

    postgresql.databases = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "PostgreSQL databases to create. Each database creates a same-name owner.";
    };

    mysql.databases = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "MariaDB databases to create. Each database creates a same-name user with full privileges.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions =
      map (database: {
        assertion = database != "";
        message = "PostgreSQL database names must not be empty.";
      }) cfg.postgresql.databases
      ++ map (database: {
        assertion = database != "";
        message = "MariaDB database names must not be empty.";
      }) cfg.mysql.databases;

    services.postgresql = {
      enable = true;
      settings = {
        port = 5432;
        max_connections = 200;
      };
      ensureDatabases = cfg.postgresql.databases;
      ensureUsers = postgresqlUsers;
    };

    services.mysql = {
      enable = true;
      package = pkgs.mariadb;
      settings.mysqld.port = 3306;
      ensureDatabases = cfg.mysql.databases;
      ensureUsers = mysqlUsers;
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Databases";
      description = "Shared PostgreSQL and MariaDB instances";
      port = 0;
      protocol = "tcp";
      hostName = resolvedName;
      expose = "local";
      dashboard.enable = false;
    };
  };
}
