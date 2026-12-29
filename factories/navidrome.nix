{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "navidrome: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "navidrome";
    resolvedOptionPath = if optionPath != null then optionPath else "navidrome";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Navidrome music streaming server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 4533;
        description = "Navidrome HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "navidrome";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Navidrome directly or through the reverse proxy.";
      };

      music_folder = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/music";
        description = "Music library directory. The default matches the media-stack music folder.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/navidrome";
        description = "Navidrome data and cache root.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file containing ND_* variables such as ND_LASTFM_APIKEY.";
      };

      enable_insights = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable the optional anonymous Navidrome insights collector.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.navidrome.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.navidrome = {
        enable = true;
        openFirewall = false;
        environmentFile = cfg.environment_file;
        settings = {
          Address = listenAddress;
          Port = cfg.port;
          MusicFolder = cfg.music_folder;
          DataFolder = "${cfg.data_dir}/data";
          CacheFolder = "${cfg.data_dir}/cache";
          EnableInsightsCollector = cfg.enable_insights;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Navidrome";
        description = "Music streaming server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Media";
        health.path = "/ping";
      };
    };
  }
