{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "ncps: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "ncps";
    resolvedOptionPath = if optionPath != null then optionPath else "ncps";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run ncps, a pull-through Nix binary cache proxy.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8501;
        description = "ncps HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "ncps";
        description = "Subdomain label and cache signing host name.";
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
        description = "Expose ncps directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/ncps";
        description = "Local cache and SQLite database directory.";
      };

      upstream_urls = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "https://cache.nixos.org" ];
        description = "Upstream binary cache URLs.";
      };

      upstream_public_keys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" ];
        description = "Public keys used to verify upstream binary cache signatures.";
      };

      max_size = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Maximum cache size such as 100G. Null disables the size cap.";
      };

      lru_schedule = lib.mkOption {
        type = lib.types.str;
        default = "0 2 * * *";
        description = "Cron schedule for LRU cleanup when max_size is set.";
      };

      prometheus_enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Expose Prometheus metrics at /metrics.";
      };

      analytics_reporting = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Send anonymous usage statistics to the ncps maintainers.";
      };

      token_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional file containing a bearer token required for GET and HEAD requests.";
      };

      allow_put_verb = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow direct PUT uploads to the cache.";
      };

      allow_delete_verb = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow DELETE requests to remove cache entries.";
      };

      sign_narinfo = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Sign narinfo files with the cache key instead of passing upstream signatures through.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.ncps.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.ncps = {
        enable = true;
        prometheus.enable = cfg.prometheus_enable;
        analytics.reporting.enable = cfg.analytics_reporting;
        server.addr = "${listenAddress}:${toString cfg.port}";
        cache = {
          hostName = cfg.host_name;
          storage.local = cfg.data_dir;
          upstream = {
            urls = cfg.upstream_urls;
            publicKeys = cfg.upstream_public_keys;
          };
          maxSize = cfg.max_size;
          lru.schedule = lib.mkIf (cfg.max_size != null) cfg.lru_schedule;
          getTokenFile = cfg.token_file;
          allowPutVerb = cfg.allow_put_verb;
          allowDeleteVerb = cfg.allow_delete_verb;
          signNarinfo = cfg.sign_narinfo;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "ncps";
        description = "Pull-through Nix binary cache proxy";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Build";
        health.path = "/healthz";
      };
    };
  }
