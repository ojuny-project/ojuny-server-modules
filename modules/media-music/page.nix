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
      # @option widget = "switch"; label = "Enable Lidarr"; group = "Lidarr";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Lidarr port"; group = "Lidarr"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8686;

      # @option widget = "text"; label = "Lidarr subdomain"; group = "Lidarr";
      ojuny.@optionPath@.host_name = "lidarr";
    };
  };
}
