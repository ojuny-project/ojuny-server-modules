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
      # @option widget = "switch"; label = "Enable @name@"; group = "Terraria"; description = "Run the Terraria dedicated server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Game port"; group = "Terraria"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7777;

      # @option widget = "text"; label = "Host name"; group = "Terraria"; description = "DNS label used in the service registry.";
      ojuny.@optionPath@.host_name = "terraria";

      # @option widget = "spin"; label = "Maximum players"; group = "Terraria"; min = 1; max = 255;
      ojuny.@optionPath@.max_players = 8;

      # @option widget = "text"; label = "World path"; group = "World";
      ojuny.@optionPath@.world_path = "/var/lib/ojuny/terraria/World.wld";

      # @option widget = "dropdown"; label = "Auto-created world size"; group = "World"; choices = [ "small" "medium" "large" ];
      ojuny.@optionPath@.auto_created_world_size = "medium";

      # @option widget = "text"; label = "Message of the day"; group = "World"; nullable = true;
      ojuny.@optionPath@.message_of_the_day = null;

      # @option widget = "switch"; label = "Cheat protection"; group = "Terraria";
      ojuny.@optionPath@.secure = false;

      # @option widget = "switch"; label = "Disable UPnP"; group = "Network";
      ojuny.@optionPath@.no_upnp = true;

      # @option widget = "switch"; label = "Open game port"; group = "Network"; description = "Open the TCP and UDP game port in the firewall.";
      ojuny.@optionPath@.open_firewall = true;

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/terraria";
    };
  };
}
