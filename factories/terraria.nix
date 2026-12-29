{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "terraria: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "terraria";
    resolvedOptionPath = if optionPath != null then optionPath else "terraria";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Terraria dedicated server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7777;
        description = "Terraria game port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "terraria";
        description = "DNS label used in the service registry.";
      };

      max_players = lib.mkOption {
        type = lib.types.ints.u8;
        default = 8;
        description = "Maximum number of players.";
      };

      world_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/terraria/World.wld";
        description = "Path to the Terraria world file.";
      };

      auto_created_world_size = lib.mkOption {
        type = lib.types.enum [
          "small"
          "medium"
          "large"
        ];
        default = "medium";
        description = "World size when the world file does not exist yet.";
      };

      message_of_the_day = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional message of the day shown to players.";
      };

      secure = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable Terraria cheat protection.";
      };

      no_upnp = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Disable automatic UPnP port forwarding.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open the TCP and UDP game port in the firewall.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/terraria";
        description = "Terraria state directory.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.max_players >= 1 && cfg.max_players <= 255;
          message = "ojuny.terraria.max_players must be between 1 and 255.";
        }
      ];

      services.terraria = {
        enable = true;
        port = cfg.port;
        maxPlayers = cfg.max_players;
        messageOfTheDay = cfg.message_of_the_day;
        worldPath = cfg.world_path;
        autoCreatedWorldSize = cfg.auto_created_world_size;
        secure = cfg.secure;
        noUPnP = cfg.no_upnp;
        openFirewall = cfg.open_firewall;
        dataDir = cfg.data_dir;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Terraria";
        description = "Dedicated Terraria game server";
        port = cfg.port;
        protocol = "tcp";
        hostName = cfg.host_name;
        expose = "direct";
        dashboard.category = "Games";
      };
    };
  }
