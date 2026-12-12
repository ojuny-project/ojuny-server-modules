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
      # @option widget = "switch"; label = "Enable Sonarr"; group = "Sonarr";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Sonarr port"; group = "Sonarr"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8989;

      # @option widget = "text"; label = "Sonarr subdomain"; group = "Sonarr";
      ojuny.@optionPath@.host_name = "sonarr";
    };
  };
}
