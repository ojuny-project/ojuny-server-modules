{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "mongodb: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "mongodb";
    resolvedOptionPath = if optionPath != null then optionPath else "mongodb";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared MongoDB document database host.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 27017;
        description = "MongoDB TCP port.";
      };

      bind_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address MongoDB binds to.";
      };

      db_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/mongodb";
        description = "MongoDB database directory.";
      };

      enable_auth = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Require authentication for MongoDB clients.";
      };

      root_password_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "File containing the initial MongoDB root password. Required when authentication is enabled.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = !cfg.enable_auth || cfg.root_password_file != null;
          message = "ojuny.mongodb.enable_auth requires root_password_file to be set.";
        }
      ];

      services.mongodb = {
        enable = true;
        bind_ip = cfg.bind_address;
        dbpath = cfg.db_path;
        enableAuth = cfg.enable_auth;
        initialRootPasswordFile = cfg.root_password_file;
        extraConfig = "net.port: ${toString cfg.port}";
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "MongoDB";
        description = "Shared document database host";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
