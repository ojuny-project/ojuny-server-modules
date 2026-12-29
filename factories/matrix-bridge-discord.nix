{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "matrix-bridge-discord: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "matrix-bridge-discord";
    resolvedOptionPath = if optionPath != null then optionPath else "matrix_bridge_discord";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Matrix Discord appservice bridge.";
      };

      homeserver_address = lib.mkOption {
        type = lib.types.str;
        default = "http://127.0.0.1:8008";
        description = "URL the bridge uses to reach the Matrix homeserver.";
      };

      homeserver_domain = lib.mkOption {
        type = lib.types.str;
        default = "matrix.lan";
        description = "Matrix server name used for user IDs and permissions.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file containing bridge secrets.";
      };

      register_to_synapse = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Add the generated appservice registration to Synapse automatically.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = !cfg.register_to_synapse || config.services.matrix-synapse.enable;
          message = "matrix-bridge-discord requires Matrix Synapse to be enabled.";
        }
      ];

      services.mautrix-discord = {
        enable = true;
        registerToSynapse = cfg.register_to_synapse;
        environmentFile = cfg.environment_file;
        settings = {
          homeserver = {
            address = cfg.homeserver_address;
            domain = cfg.homeserver_domain;
          };
          bridge.permissions = {
            "${cfg.homeserver_domain}" = "user";
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Matrix Discord bridge";
        description = "Appservice bridge between Discord and Matrix";
        port = 29334;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
