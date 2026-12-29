{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "minecraft-server: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "minecraft-server";
    resolvedOptionPath = if optionPath != null then optionPath else "minecraft_server";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the dedicated Minecraft Java server.";
      };

      eula = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Confirm acceptance of the Minecraft End User License Agreement.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 25565;
        description = "Minecraft game TCP port.";
      };

      difficulty = lib.mkOption {
        type = lib.types.enum [
          "peaceful"
          "easy"
          "normal"
          "hard"
        ];
        default = "normal";
        description = "Minecraft world difficulty.";
      };

      max_players = lib.mkOption {
        type = lib.types.ints.positive;
        default = 20;
        description = "Maximum number of players.";
      };

      motd = lib.mkOption {
        type = lib.types.str;
        default = "Ojuny Minecraft server";
        description = "Message of the day shown in the server list.";
      };

      white_list = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Only allow whitelisted players to join.";
      };

      online_mode = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Authenticate players with Mojang. Disable only for offline testing.";
      };

      jvm_opts = lib.mkOption {
        type = lib.types.str;
        default = "-Xmx2048M -Xms2048M";
        description = "JVM options for the Minecraft server.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/minecraft";
        description = "Minecraft server data directory.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.eula;
          message = "minecraft-server requires eula = true to accept the Minecraft EULA.";
        }
      ];

      services.minecraft-server = {
        enable = true;
        eula = cfg.eula;
        dataDir = cfg.data_dir;
        openFirewall = false;
        declarative = true;
        jvmOpts = cfg.jvm_opts;
        serverProperties = {
          server-port = cfg.port;
          difficulty = cfg.difficulty;
          max-players = cfg.max_players;
          motd = cfg.motd;
          white-list = cfg.white_list;
          "online-mode" = cfg.online_mode;
          "enable-rcon" = false;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Minecraft server";
        description = "Dedicated Minecraft Java server";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "direct";
        dashboard.category = "Games";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
