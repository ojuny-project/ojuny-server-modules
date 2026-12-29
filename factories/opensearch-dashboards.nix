{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "opensearch-dashboards: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "opensearch-dashboards";
    resolvedOptionPath = if optionPath != null then optionPath else "opensearch_dashboards";
    cfg = config.ojuny.${resolvedOptionPath};
    opensearch = config.ojuny.opensearch or { };
    opensearchPort = opensearch.port or 9200;
    opensearchUrl =
      if cfg.opensearch_url != "" then
        cfg.opensearch_url
      else
        "http://127.0.0.1:${toString opensearchPort}";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${cfg.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run OpenSearch Dashboards as the OpenSearch web UI.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5601;
        description = "OpenSearch Dashboards HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "dashboards";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose OpenSearch Dashboards directly or through the reverse proxy.";
      };

      opensearch_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional OpenSearch URL. Empty uses the local opensearch module port on loopback.";
      };

      disable_security = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Disable the Dashboards security plugin to match the default local OpenSearch configuration.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = opensearch.enable or false;
          message = "OpenSearch Dashboards requires the OpenSearch service to be enabled.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.opensearch_dashboards.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.opensearch-dashboards = {
        enable = true;
        package =
          if cfg.disable_security then
            pkgs.opensearch-dashboards.override { disableSecurity = true; }
          else
            pkgs.opensearch-dashboards;
        settings = {
          server.host = listenAddress;
          server.port = cfg.port;
          opensearch.hosts = [ opensearchUrl ];
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "OpenSearch Dashboards";
        description = "Web UI for OpenSearch";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Search";
        health.path = "/api/status";
      };
    };
  }
