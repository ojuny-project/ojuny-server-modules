{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "komga: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "komga";
    resolvedOptionPath = if optionPath != null then optionPath else "komga";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Komga as a comics, manga, and ebook server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8083;
        description = "Komga HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "komga";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Komga directly or through the reverse proxy.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/komga";
        description = "Komga state and configuration directory.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      services.komga = lib.mkIf cfg.enable {
        enable = true;
        stateDir = cfg.state_dir;
        openFirewall = false;
        settings.server.port = cfg.port;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Komga";
        description = "Comics and manga media server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Media";
      };
    };
  }
