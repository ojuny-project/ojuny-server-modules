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
      # @option widget = "switch"; label = "Enable Factorio"; group = "Factorio"; description = "Run a dedicated headless Factorio server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Game port"; group = "Factorio"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 34197;

      # @option widget = "text"; label = "DNS label"; group = "Factorio";
      ojuny.@optionPath@.host_name = "factorio";

      # @option widget = "text"; label = "Bind address"; group = "Factorio"; advanced = true;
      ojuny.@optionPath@.bind = "0.0.0.0";

      # @option widget = "text"; label = "Save name"; group = "Factorio";
      ojuny.@optionPath@.save_name = "default";

      # @option widget = "text"; label = "Game name"; group = "Factorio";
      ojuny.@optionPath@.game_name = "Ojuny Factorio";

      # @option widget = "text"; label = "Description"; group = "Factorio";
      ojuny.@optionPath@.description = "Ojuny Factorio server";

      # @option widget = "list"; label = "Admins"; itemLabel = "Player"; addLabel = "Add admin"; group = "Access";
      ojuny.@optionPath@.admins = [ ];

      # @option widget = "list"; label = "Allowed players"; itemLabel = "Player"; addLabel = "Add player"; group = "Access";
      ojuny.@optionPath@.allowed_players = [ ];

      # @option widget = "switch"; label = "Public listing"; group = "Factorio"; description = "Publish the game on the official Factorio matching server.";
      ojuny.@optionPath@.public = false;

      # @option widget = "switch"; label = "LAN discovery"; group = "Factorio";
      ojuny.@optionPath@.lan = false;

      # @option widget = "switch"; label = "Require user verification"; group = "Access";
      ojuny.@optionPath@.require_user_verification = true;

      # @option widget = "text"; label = "Extra settings file"; group = "Access"; advanced = true; nullable = true; description = "JSON file merged into server-settings.json before startup, for passwords and tokens.";
      ojuny.@optionPath@.extra_settings_file = null;
    };
  };
}
