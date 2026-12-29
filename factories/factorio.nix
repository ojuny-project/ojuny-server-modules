{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "factorio: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "factorio";
    resolvedOptionPath = if optionPath != null then optionPath else "factorio";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a dedicated headless Factorio server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 34197;
        description = "UDP game port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "factorio";
        description = "DNS label used for the game server.";
      };

      bind = lib.mkOption {
        type = lib.types.str;
        default = "0.0.0.0";
        description = "Address the game server binds to.";
      };

      save_name = lib.mkOption {
        type = lib.types.str;
        default = "default";
        description = "Save name created on first start.";
      };

      game_name = lib.mkOption {
        type = lib.types.str;
        default = "Ojuny Factorio";
        description = "Name shown in the server browser.";
      };

      description = lib.mkOption {
        type = lib.types.str;
        default = "Ojuny Factorio server";
        description = "Description shown in the server browser.";
      };

      admins = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Player names with admin rights.";
      };

      allowed_players = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Player names allowed to connect. Empty keeps the server whitelist open.";
      };

      public = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Publish the server on the official Factorio matching server.";
      };

      lan = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Broadcast the server on the local network.";
      };

      require_user_verification = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Require connecting clients to have a verified Factorio account.";
      };

      extra_settings_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional JSON file merged into server-settings.json, for game passwords and tokens.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.factorio = {
        enable = true;
        port = cfg.port;
        bind = cfg.bind;
        saveName = cfg.save_name;
        game-name = cfg.game_name;
        description = cfg.description;
        admins = cfg.admins;
        allowedPlayers = cfg.allowed_players;
        public = cfg.public;
        lan = cfg.lan;
        requireUserVerification = cfg.require_user_verification;
        extraSettingsFile = cfg.extra_settings_file;
        openFirewall = false;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Factorio";
        description = "Dedicated Factorio game server";
        port = cfg.port;
        protocol = "udp";
        hostName = cfg.host_name;
        expose = "direct";
        proxy.enable = false;
        dashboard.category = "Games";
        health.enable = false;
      };
    };
  }
