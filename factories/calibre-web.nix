{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "calibre-web: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "calibre-web";
    resolvedOptionPath = if optionPath != null then optionPath else "calibre_web";
    cfg = config.ojuny.${resolvedOptionPath};
    media = config.ojuny.media or { };
    mediaEnabled = media.enable or false;
    effectiveLibraryDir =
      if cfg.library_dir != null then
        cfg.library_dir
      else if mediaEnabled then
        "${media.root or "/var/lib/ojuny/media"}/books"
      else
        "/var/lib/ojuny/media/books";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Calibre-Web for an existing Calibre library.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "books";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8083;
        description = "Loopback port used by the Calibre-Web web interface.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/calibre-web";
        description = "Calibre-Web state directory.";
      };

      library_dir = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Existing Calibre library directory containing metadata.db. Defaults to the media stack books path when available.";
      };

      enable_conversion = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable ebook conversion through the packaged Calibre tools.";
      };

      enable_kepubify = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable kepub conversion for Kobo readers.";
      };

      enable_uploading = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow books to be uploaded through Calibre-Web.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Calibre-Web requires the reverse proxy to be enabled.";
        }
      ];

      services.calibre-web = {
        enable = true;
        listen = {
          ip = "127.0.0.1";
          port = cfg.port;
        };
        dataDir = cfg.data_dir;
        openFirewall = false;
        options = {
          calibreLibrary = effectiveLibraryDir;
          enableBookConversion = cfg.enable_conversion;
          enableKepubify = cfg.enable_kepubify;
          enableBookUploading = cfg.enable_uploading;
        };
      };

      users.users.calibre-web.extraGroups = lib.optional mediaEnabled "media";

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Calibre-Web";
        description = "Calibre library web frontend";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Media";
        health.path = "/";
      };
    };
  }
