{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "memcached: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "memcached";
    resolvedOptionPath = if optionPath != null then optionPath else "memcached";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared Memcached in-memory cache.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 11211;
        description = "Memcached TCP port.";
      };

      listen_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address Memcached listens on.";
      };

      max_memory = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 64;
        description = "Maximum memory use in MiB.";
      };

      max_connections = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 1024;
        description = "Maximum number of simultaneous connections.";
      };

      enable_unix_socket = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Listen on /run/memcached/memcached.sock instead of TCP.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.memcached = {
        enable = true;
        listen = cfg.listen_address;
        port = cfg.port;
        maxMemory = cfg.max_memory;
        maxConnections = cfg.max_connections;
        enableUnixSocket = cfg.enable_unix_socket;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Memcached";
        description = "Shared in-memory cache";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
