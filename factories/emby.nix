{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "emby: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "emby";
    resolvedOptionPath = if optionPath != null then optionPath else "emby";
    cfg = config.ojuny.${resolvedOptionPath};
    media = config.ojuny.media or { };
    mediaEnabled = media.enable or false;
    effectiveConfigDir =
      if cfg.config_dir != null then
        cfg.config_dir
      else if mediaEnabled then
        "${media.config_root or "/var/lib/ojuny/media-config"}/emby"
      else
        "/var/lib/ojuny/emby";
    effectiveMediaRoot =
      if cfg.media_root != null then
        cfg.media_root
      else if mediaEnabled then
        media.root or "/var/lib/ojuny/media"
      else
        "/var/lib/ojuny/media";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    timeZone = if config.time.timeZone != null then config.time.timeZone else "UTC";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the OCI Emby media server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "emby";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8096;
        description = "Emby HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Emby directly or through the reverse proxy.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "emby/embyserver:latest";
        description = "Emby server container image. Pin a tag for reproducibility.";
      };

      config_dir = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Emby configuration directory. Empty uses the media stack config root when available.";
      };

      media_root = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Media library root mounted at /media. Empty uses the media stack root when available.";
      };

      uid = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 1000;
        description = "Host UID Emby runs as inside the container.";
      };

      gid = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 1000;
        description = "Host GID Emby runs as inside the container.";
      };

      hardware_transcoding = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Pass /dev/dri into the container for hardware transcoding.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.emby.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${effectiveConfigDir} 0750 ${toString cfg.uid} ${toString cfg.gid} -"
      ];

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      virtualisation.oci-containers.containers.${resolvedName} = {
        image = cfg.image;
        ports = [ "${bindAddress}:${toString cfg.port}:8096" ];
        volumes = [
          "${effectiveConfigDir}:/config"
          "${effectiveMediaRoot}:/media:ro"
        ];
        environment = {
          TZ = timeZone;
          UID = toString cfg.uid;
          GID = toString cfg.gid;
          GIDLIST = toString cfg.gid;
        };
        extraOptions = lib.optional cfg.hardware_transcoding "--device=/dev/dri:/dev/dri";
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Emby";
        description = "Media server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Media";
        health.path = "/";
      };
    };
  }
