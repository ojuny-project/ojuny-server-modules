{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "opensearch: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "opensearch";
    resolvedOptionPath = if optionPath != null then optionPath else "opensearch";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "direct" then "0.0.0.0" else "127.0.0.1";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run OpenSearch as a search and log index.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9200;
        description = "OpenSearch HTTP port.";
      };

      transport_port = lib.mkOption {
        type = lib.types.port;
        default = 9300;
        description = "OpenSearch transport port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "opensearch";
        description = "Subdomain label when the HTTP API is exposed through the proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "direct"
          "proxy"
        ];
        default = "local";
        description = "Expose OpenSearch locally, directly on all interfaces or through the proxy.";
      };

      cluster_name = lib.mkOption {
        type = lib.types.str;
        default = "ojuny";
        description = "OpenSearch cluster name.";
      };

      java_heap = lib.mkOption {
        type = lib.types.str;
        default = "1g";
        description = "Initial and maximum Java heap size, for example 1g or 2g.";
      };

      disable_security = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Disable the OpenSearch security plugin for local single-node use.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.opensearch.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [
        cfg.port
        cfg.transport_port
      ];

      services.opensearch = {
        enable = true;
        settings = {
          "network.host" = listenAddress;
          "http.port" = cfg.port;
          "transport.port" = cfg.transport_port;
          "cluster.name" = cfg.cluster_name;
          "discovery.type" = "single-node";
          "plugins.security.disabled" = cfg.disable_security;
        };
        extraJavaOptions = [
          "-Xms${cfg.java_heap}"
          "-Xmx${cfg.java_heap}"
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "OpenSearch";
        description = "Search and log index";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Search";
        dashboard.enable = cfg.expose != "local";
        health.path = "/_cluster/health";
      };
    };
  }
