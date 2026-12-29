{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "dufs: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "dufs";
    resolvedOptionPath = if optionPath != null then optionPath else "dufs";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddresses = if cfg.expose == "proxy" then [ "127.0.0.1" ] else [ "0.0.0.0" ];
    effectiveEnvironmentFile = if cfg.environment_file != null then cfg.environment_file else null;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the dufs lightweight web file server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "dufs";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5000;
        description = "dufs HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose dufs directly or through the reverse proxy.";
      };

      serve_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/dufs";
        description = "Directory served by dufs. The default directory is created automatically; any other path must already exist.";
      };

      allow_upload = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow file uploads through the web interface and WebDAV.";
      };

      allow_delete = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow file deletion through the web interface and WebDAV.";
      };

      allow_search = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow searching files.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file containing DUFS_AUTH for access control.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.dufs.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.dufs = {
        enable = true;
        servePath = cfg.serve_path;
        bindAddresses = bindAddresses;
        port = cfg.port;
        openFirewall = false;
        environmentFile = effectiveEnvironmentFile;
        settings = {
          "allow-upload" = cfg.allow_upload;
          "allow-delete" = cfg.allow_delete;
          "allow-search" = cfg.allow_search;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Dufs";
        description = "Lightweight web file server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Files";
        health.path = "/";
      };
    };
  }
