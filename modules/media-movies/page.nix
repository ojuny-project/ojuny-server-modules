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
      # @option widget = "switch"; label = "Enable Radarr"; group = "Radarr";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Radarr port"; group = "Radarr"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7878;

      # @option widget = "text"; label = "Radarr subdomain"; group = "Radarr";
      ojuny.@optionPath@.host_name = "radarr";
    };
  };
}
