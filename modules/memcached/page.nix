# @server-module repo=@repo@ input=@input@ id=@id@ rev=@rev@ backendVersion=@backendVersion@

{ inputs, ... }:
{
  flake.modules.nixos.@moduleName@ = {
    imports = [
      (inputs.@input@.lib.@factory@ {
        name = "@name@";
        optionPath = "@optionRoot@";
        instance = @instance@;
      })
    ];

    config = {
      # @option widget = "switch"; label = "Enable @name@"; group = "Cache"; description = "Run the shared Memcached in-memory cache.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "TCP port"; group = "Cache"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 11211;

      # @option widget = "text"; label = "Listen address"; group = "Cache"; advanced = true;
      ojuny.@optionPath@.listen_address = "127.0.0.1";

      # @option widget = "spin"; label = "Maximum memory"; group = "Cache"; min = 8; max = 65536; description = "Maximum memory use in MiB.";
      ojuny.@optionPath@.max_memory = 64;

      # @option widget = "spin"; label = "Maximum connections"; group = "Cache"; min = 16; max = 65535; advanced = true;
      ojuny.@optionPath@.max_connections = 1024;

      # @option widget = "switch"; label = "Unix socket"; group = "Cache"; description = "Listen on /run/memcached/memcached.sock instead of TCP.";
      ojuny.@optionPath@.enable_unix_socket = false;
    };
  };
}
