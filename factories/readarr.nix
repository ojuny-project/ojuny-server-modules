{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "readarr: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "readarr";
    resolvedOptionPath = if optionPath != null then optionPath else "readarr";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Readarr for book acquisition and library automation.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "readarr";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8787;
        description = "Readarr web port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Readarr directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media-config/readarr";
        description = "Readarr configuration and database directory.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.media = { };

      services.readarr = {
        enable = true;
        dataDir = cfg.data_dir;
        group = "media";
        openFirewall = false;
        settings = {
          server.port = cfg.port;
          auth = {
            method = "External";
            required = "DisabledForLocalAddresses";
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Readarr";
        description = "Book acquisition manager";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Media";
      };
    };
  }
