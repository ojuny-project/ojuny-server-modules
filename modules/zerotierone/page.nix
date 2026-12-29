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
      # @option widget = "switch"; label = "Enable @name@"; group = "ZeroTier"; description = "Run the ZeroTier overlay network agent and local controller.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "list"; label = "Join networks"; itemLabel = "Network ID"; addLabel = "Add network"; group = "ZeroTier"; description = "ZeroTier Network IDs joined on startup.";
      ojuny.@optionPath@.join_networks = [ ];

      # @option widget = "spin"; label = "Port"; group = "ZeroTier"; advanced = true; min = 1; max = 65535;
      ojuny.@optionPath@.port = 9993;
    };
  };
}
