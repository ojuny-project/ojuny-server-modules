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
      # @option widget = "switch"; label = "Enable @name@"; group = "Minecraft"; description = "Run the dedicated Minecraft Java server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "switch"; label = "Accept Minecraft EULA"; group = "Minecraft"; description = "Confirm acceptance of the Minecraft End User License Agreement.";
      ojuny.@optionPath@.eula = false;

      # @option widget = "spin"; label = "Game port"; group = "Minecraft"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 25565;

      # @option widget = "dropdown"; label = "Difficulty"; group = "Minecraft"; choices = [ "peaceful" "easy" "normal" "hard" ];
      ojuny.@optionPath@.difficulty = "normal";

      # @option widget = "spin"; label = "Maximum players"; group = "Minecraft"; min = 1; max = 100;
      ojuny.@optionPath@.max_players = 20;

      # @option widget = "text"; label = "Message of the day"; group = "Minecraft";
      ojuny.@optionPath@.motd = "Ojuny Minecraft server";

      # @option widget = "switch"; label = "Whitelist"; group = "Minecraft"; description = "Only allow whitelisted players to join.";
      ojuny.@optionPath@.white_list = false;

      # @option widget = "switch"; label = "Online mode"; group = "Minecraft"; description = "Authenticate players with Mojang. Disable only for offline testing.";
      ojuny.@optionPath@.online_mode = true;

      # @option widget = "text"; label = "JVM options"; group = "Minecraft"; advanced = true;
      ojuny.@optionPath@.jvm_opts = "-Xmx2048M -Xms2048M";

      # @option widget = "text"; label = "Server directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/minecraft";
    };
  };
}
