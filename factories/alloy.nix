{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "alloy: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "alloy";
    resolvedOptionPath = if optionPath != null then optionPath else "alloy";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";

    alloyConfig = ''
      logging {
        level = "info"
        format = "logfmt"
      }
    ''
    + lib.optionalString (cfg.loki_url != null) ''
      loki.source.journal "journal" {
        forward_to = [loki.write.loki.receiver]
        max_age = "${cfg.journal_max_age}"
      }

      loki.write "loki" {
        endpoint {
          url = "${lib.removeSuffix "/" cfg.loki_url}/loki/api/v1/push"
        }
      }
    ''
    + lib.optionalString (cfg.prometheus_url != null) ''
        prometheus.exporter.unix "host" {
      }

        prometheus.scrape "host" {
          targets = prometheus.exporter.unix.host.targets
          forward_to = [prometheus.remote_write.prometheus.receiver]
        }

        prometheus.remote_write "prometheus" {
          endpoint {
            url = "${lib.removeSuffix "/" cfg.prometheus_url}/api/v1/write"
          }
        }
    '';
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Grafana Alloy to collect logs and host metrics.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 12345;
        description = "Alloy HTTP UI and metrics listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "alloy";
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
          "local"
        ];
        default = "proxy";
        description = "Expose the Alloy UI through the proxy, directly, or only on loopback.";
      };

      loki_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Base URL of a Loki instance, for example http://loki:3100. When set, journal logs are pushed to it.";
      };

      prometheus_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Base URL of a Prometheus remote-write endpoint, for example http://127.0.0.1:9090. When set, host metrics are remote-written.";
      };

      journal_max_age = lib.mkOption {
        type = lib.types.str;
        default = "12h";
        description = "Maximum journal age kept by loki.source.journal before it is flushed.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Alloy with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.loki_url != null || cfg.prometheus_url != null;
          message = "Alloy needs at least one of loki_url or prometheus_url so collected telemetry has a destination.";
        }
      ];

      environment.etc."alloy/config.alloy".text = alloyConfig;

      services.alloy = {
        enable = true;
        configPath = "/etc/alloy";
        extraFlags = [
          "--server.http.listen-addr=${bind}:${toString cfg.port}"
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Grafana Alloy";
        description = "Log and metric collector";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.enable = cfg.expose == "proxy";
        proxy.localOnly = true;
        dns.enable = cfg.expose != "local";
        dashboard.enable = cfg.expose != "local";
        health.enable = cfg.expose != "local";
        dashboard.category = "Monitoring";
      };
    };
  }
