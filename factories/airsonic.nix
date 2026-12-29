{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "airsonic: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "airsonic";
    resolvedOptionPath = if optionPath != null then optionPath else "airsonic";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Airsonic.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 4040;
        description = "Loopback HTTP port for Airsonic.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "airsonic";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose Airsonic directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/airsonic";
        description = "Airsonic configuration and metadata directory.";
      };

      music_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/music";
        description = "Shared music library directory that Airsonic is expected to scan.";
      };

      max_memory = lib.mkOption {
        type = lib.types.ints.positive;
        default = 512;
        description = "Maximum Java heap size in megabytes for Airsonic.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Airsonic with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.media = { };
      users.groups.airsonic = { };
      users.users.airsonic.extraGroups = [ "media" ];

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 airsonic airsonic -"
      ];

      services.airsonic = {
        enable = true;
        home = cfg.data_dir;
        listenAddress = bind;
        port = cfg.port;
        maxMemory = cfg.max_memory;
        virtualHost = null;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Airsonic";
        description = "Subsonic-compatible music streaming server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Media";
      };
    };
  }
