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
      # @option widget = "switch"; label = "Enable Redis"; group = "Redis";
      ojuny.@optionPath@.enable = false;

      # @option widget = "dropdown"; label = "Implementation"; group = "Redis"; choices = [ "redis" "valkey" ]; description = "Run Redis or the Valkey-compatible implementation.";
      ojuny.@optionPath@.implementation = "redis";

      # @option widget = "spin"; label = "Port"; group = "Redis"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 6379;

      # @option widget = "text"; label = "Bind address"; group = "Redis"; nullable = true;
      ojuny.@optionPath@.bind = "127.0.0.1";

      # @option widget = "switch"; label = "Append-only persistence"; group = "Redis";
      ojuny.@optionPath@.append_only = false;

      # @option widget = "text"; label = "Maximum memory"; group = "Redis"; description = "Optional limit such as 512mb. Empty keeps the server default.";
      ojuny.@optionPath@.maxmemory = "";
    };
  };
}
