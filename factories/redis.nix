{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "redis: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "redis";
    resolvedOptionPath = if optionPath != null then optionPath else "redis";
    cfg = config.ojuny.${resolvedOptionPath};
    package = if cfg.implementation == "valkey" then pkgs.valkey else pkgs.redis;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared Redis-compatible cache and queue host.";
      };

      implementation = lib.mkOption {
        type = lib.types.enum [
          "redis"
          "valkey"
        ];
        default = "redis";
        description = "Server implementation to run. Select valkey to use the Valkey package.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 6379;
        description = "Redis TCP port.";
      };

      bind = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "127.0.0.1";
        description = "Interface to bind. Null listens on all interfaces.";
      };

      append_only = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable append-only persistence.";
      };

      maxmemory = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional memory limit such as 512mb. Empty keeps the server default.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.redis = {
        package = package;
        vmOverCommit = true;
        servers.${resolvedName} = {
          enable = true;
          port = cfg.port;
          bind = cfg.bind;
          openFirewall = false;
          appendOnly = cfg.append_only;
          settings = lib.optionalAttrs (cfg.maxmemory != "") {
            maxmemory = cfg.maxmemory;
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = if cfg.implementation == "valkey" then "Valkey" else "Redis";
        description = "Shared cache and queue host";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
