{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "alertmanager: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "alertmanager";
    resolvedOptionPath = if optionPath != null then optionPath else "alertmanager";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    scheme = if cfg.public_host != null && config.ojuny.proxy.tls then "https" else "http";
    externalUrl =
      if cfg.public_host != null then "${scheme}://${cfg.public_host}" else "http://${fqdn}";
    receiverName = if cfg.webhook_url != null then "webhook" else "default";
    receivers =
      if cfg.webhook_url != null then
        [
          {
            name = "webhook";
            webhook_configs = [
              {
                url = cfg.webhook_url;
                send_resolved = true;
              }
            ];
          }
        ]
      else
        [
          {
            name = "default";
          }
        ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Prometheus Alertmanager for the monitoring stack.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9093;
        description = "Alertmanager HTTP and API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "alertmanager";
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
        description = "Expose Alertmanager directly or through the reverse proxy.";
      };

      resolve_timeout = lib.mkOption {
        type = lib.types.str;
        default = "5m";
        description = "Alertmanager resolve_timeout duration.";
      };

      group_wait = lib.mkOption {
        type = lib.types.str;
        default = "30s";
        description = "How long to wait before sending an alert group.";
      };

      group_interval = lib.mkOption {
        type = lib.types.str;
        default = "5m";
        description = "How long to wait before sending updates for an alert group.";
      };

      repeat_interval = lib.mkOption {
        type = lib.types.str;
        default = "4h";
        description = "How long to wait before repeating an already delivered alert.";
      };

      webhook_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional default webhook receiver URL. When null, the default receiver is a null receiver.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Alertmanager with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.ojuny.monitoring.enable;
          message = "Alertmanager requires the monitoring module to be enabled.";
        }
      ];

      services.prometheus = {
        alertmanagers = [
          {
            static_configs = [
              {
                targets = [ "127.0.0.1:${toString cfg.port}" ];
              }
            ];
          }
        ];
      };

      services.prometheus.alertmanager = {
        enable = true;
        listenAddress = bind;
        port = cfg.port;
        openFirewall = false;
        webExternalUrl = externalUrl;
        configuration = {
          global = {
            resolve_timeout = cfg.resolve_timeout;
          };
          route = {
            receiver = receiverName;
            group_by = [
              "alertname"
              "service"
              "instance"
            ];
            group_wait = cfg.group_wait;
            group_interval = cfg.group_interval;
            repeat_interval = cfg.repeat_interval;
          };
          inherit receivers;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Alertmanager";
        description = "Prometheus alert routing and silencing";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Monitoring";
      };
    };
  }
