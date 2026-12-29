{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "audiobookshelf: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "audiobookshelf";
    resolvedOptionPath = if optionPath != null then optionPath else "audiobookshelf";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Audiobookshelf.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Audiobookshelf HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "audiobookshelf";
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
        description = "Expose Audiobookshelf directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "audiobookshelf";
        description = "Audiobookshelf state directory name under /var/lib.";
      };

      library_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/audiobooks";
        description = "Directory created for the shared audiobook and podcast library.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Audiobookshelf with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.media = { };
      users.users.audiobookshelf.extraGroups = [ "media" ];

      systemd.tmpfiles.rules = [
        "d ${cfg.library_dir} 0775 audiobookshelf media -"
      ];

      services.audiobookshelf = {
        enable = true;
        dataDir = cfg.data_dir;
        host = bind;
        port = cfg.port;
        openFirewall = false;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Audiobookshelf";
        description = "Audiobook and podcast library server";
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
