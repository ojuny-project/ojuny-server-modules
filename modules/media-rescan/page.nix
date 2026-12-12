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
      # @option widget = "switch"; label = "Enable rescan"; group = "Rescan"; description = "Periodically re-search monitored media that is missing on disk.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Interval"; group = "Rescan"; description = "Delay between rescan passes, in systemd time syntax (for example 6h or 1d).";
      ojuny.@optionPath@.interval = "6h";

      # @option widget = "spin"; label = "Searches per pass"; group = "Rescan"; min = 1; max = 50;
      ojuny.@optionPath@.max_searches = 5;
    };
  };
}
