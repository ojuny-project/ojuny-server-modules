{ instance ? null, name ? null, optionPath ? null }:
if instance == null then
  throw "nginx: instance is required for a reusable module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "nginx_" + instance;
  resolvedOptionPath = if optionPath != null then optionPath else "nginx";
  cfg = config.ojuny.${resolvedOptionPath}.${instance};
in
{
  options.ojuny.${resolvedOptionPath}.${instance} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable the nginx instance.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8080;
      description = "Loopback HTTP port for this instance. Use a different port for every enabled instance.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = instance;
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };

    static_root = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Directory served as the site root.";
    };

    proxy_upstream = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional upstream URL. Requests are proxied to it instead of the static root.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.static_root != null || cfg.proxy_upstream != null;
        message = "nginx instance ${instance} needs a static_root or a proxy_upstream.";
      }
    ];

    services.nginx = {
      enable = true;
      virtualHosts.${cfg.host_name} = {
        listen = [
          {
            addr = "127.0.0.1";
            port = cfg.port;
            ssl = false;
          }
        ];
        root = cfg.static_root;
        locations = lib.mkIf (cfg.proxy_upstream != null) {
          "/".proxyPass = cfg.proxy_upstream;
        };
      };
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Nginx (${instance})";
      description = "Local web server instance behind the core proxy";
      port = cfg.port;
      protocol = "http";
      hostName = cfg.host_name;
      expose = "proxy";
      dashboard.category = "Services";
    };
  };
}
