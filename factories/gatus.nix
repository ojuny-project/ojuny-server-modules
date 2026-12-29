{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gatus: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gatus";
    resolvedOptionPath = if optionPath != null then optionPath else "gatus";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";

    generatedEndpoints =
      lib.mapAttrsToList
        (serviceName: service: {
          name = serviceName;
          url = "http://${service.hostName}.${serviceDomain}${service.health.path}";
          interval = "60s";
          conditions = [ "[STATUS] == 200" ];
        })
        (
          lib.filterAttrs (
            _: service: service.enable && service.expose == "proxy" && service.health.enable && service.port > 0
          ) config.ojuny.services
        );

    userNames = map (endpoint: endpoint.name) cfg.endpoints;
    configuredEndpoints =
      lib.filter (endpoint: !(builtins.elem endpoint.name userNames)) generatedEndpoints
      ++ map (endpoint: {
        inherit (endpoint) name url interval;
        conditions = [ "[STATUS] == 200" ];
      }) cfg.endpoints;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Gatus as an endpoint and status monitor.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8095;
        description = "HTTP port for the Gatus web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "gatus";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Gatus directly or through the reverse proxy.";
      };

      endpoints = lib.mkOption {
        type = lib.types.listOf (
          lib.types.submodule {
            options = {
              name = lib.mkOption {
                type = lib.types.str;
                default = "";
                description = "Endpoint display name.";
              };
              url = lib.mkOption {
                type = lib.types.str;
                default = "";
                description = "HTTP URL checked by Gatus.";
              };
              interval = lib.mkOption {
                type = lib.types.str;
                default = "1m";
                description = "Check interval in Gatus duration syntax.";
              };
            };
          }
        );
        default = [ ];
        description = "Additional HTTP endpoints checked by Gatus.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = lib.all (endpoint: endpoint.name != "" && endpoint.url != "") cfg.endpoints;
          message = "Every Gatus endpoint needs a name and a URL.";
        }
      ];

      services.gatus = {
        enable = true;
        openFirewall = false;
        settings = {
          web = {
            address = bindAddress;
            port = cfg.port;
          };
          ui.title = "Ojuny status";
          endpoints = configuredEndpoints;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Gatus";
        description = "Endpoint and status monitor";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Monitoring";
        health.path = "/";
      };
    };
  }
