{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "silverbullet: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "silverbullet";
    resolvedOptionPath = if optionPath != null then optionPath else "silverbullet";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the SilverBullet Markdown knowledge base.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3001;
        description = "SilverBullet HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "silverbullet";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      space_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/silverbullet";
        description = "Directory holding the SilverBullet Markdown space.";
      };

      env_file = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional environment file with SB_USER or SB_AUTH_TOKEN.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra command-line arguments passed to SilverBullet.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "SilverBullet requires the reverse proxy to be enabled.";
        }
      ];

      services.silverbullet = {
        enable = true;
        listenAddress = "127.0.0.1";
        listenPort = cfg.port;
        spaceDir = cfg.space_dir;
        envFile = cfg.env_file;
        extraArgs = cfg.extra_args;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "SilverBullet";
        description = "Markdown knowledge base";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Notes";
      };
    };
  }
