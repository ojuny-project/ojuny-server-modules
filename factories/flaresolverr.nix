{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "flaresolverr: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "flaresolverr";
    resolvedOptionPath = if optionPath != null then optionPath else "flaresolverr";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run FlareSolverr as an internal browser proxy.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8191;
        description = "HTTP port for the FlareSolverr API.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "flaresolverr";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "proxy"
        ];
        default = "local";
        description = "Keep FlareSolverr local for internal clients or expose it through the reverse proxy.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.flaresolverr = {
        enable = true;
        port = cfg.port;
        openFirewall = false;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "FlareSolverr";
        description = "Cloudflare challenge solver proxy";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.enable = cfg.expose != "local";
        dashboard.category = "Network";
        health.enable = cfg.expose != "local";
      };
    };
  }
