{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "zerotierone: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "zerotierone";
    resolvedOptionPath = if optionPath != null then optionPath else "zerotierone";
    cfg = config.ojuny.${resolvedOptionPath};
    jsonFormat = pkgs.formats.json { };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the ZeroTier overlay network agent and local controller.";
      };

      join_networks = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "ZeroTier Network IDs joined on startup.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9993;
        description = "ZeroTier transport and local controller UDP port.";
      };

      local_conf = lib.mkOption {
        type = jsonFormat.type;
        default = { };
        description = "Optional local.conf settings written for ZeroTier.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      services.zerotierone = lib.mkIf cfg.enable {
        enable = true;
        joinNetworks = cfg.join_networks;
        port = cfg.port;
        localConf = cfg.local_conf;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "ZeroTier One";
        description = "Overlay network agent and local controller";
        port = cfg.port;
        protocol = "udp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
