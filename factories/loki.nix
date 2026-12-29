{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "loki: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "loki";
    resolvedOptionPath = if optionPath != null then optionPath else "loki";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Grafana Loki as the log aggregation store.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3100;
        description = "Loki HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "loki";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Loki directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/loki";
        description = "Loki data directory for chunks, indexes, rules, and compaction.";
      };

      retention = lib.mkOption {
        type = lib.types.str;
        default = "720h";
        description = "Log retention period in Prometheus duration syntax.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${cfg.data_dir} 0750 loki loki -"
        "d ${cfg.data_dir}/chunks 0750 loki loki -"
        "d ${cfg.data_dir}/rules 0750 loki loki -"
        "d ${cfg.data_dir}/index 0750 loki loki -"
        "d ${cfg.data_dir}/index_cache 0750 loki loki -"
        "d ${cfg.data_dir}/compactor 0750 loki loki -"
      ];

      services.loki = lib.mkIf cfg.enable {
        enable = true;
        dataDir = cfg.data_dir;
        configuration = {
          auth_enabled = false;
          analytics.reporting_enabled = false;
          server = {
            http_listen_address = bindAddress;
            http_listen_port = cfg.port;
            grpc_listen_address = "127.0.0.1";
            grpc_listen_port = 9096;
          };
          common = {
            path_prefix = cfg.data_dir;
            replication_factor = 1;
            ring = {
              instance_addr = "127.0.0.1";
              kvstore.store = "inmemory";
            };
            storage.filesystem = {
              chunks_directory = "${cfg.data_dir}/chunks";
              rules_directory = "${cfg.data_dir}/rules";
            };
          };
          schema_config.configs = [
            {
              from = "2024-04-01";
              store = "tsdb";
              object_store = "filesystem";
              schema = "v13";
              index = {
                prefix = "index_";
                period = "24h";
              };
            }
          ];
          storage_config = {
            tsdb_shipper = {
              active_index_directory = "${cfg.data_dir}/index";
              cache_location = "${cfg.data_dir}/index_cache";
            };
            filesystem.directory = "${cfg.data_dir}/chunks";
          };
          limits_config.retention_period = cfg.retention;
          compactor = {
            working_directory = "${cfg.data_dir}/compactor";
            retention_enabled = true;
            delete_request_store = "filesystem";
          };
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Loki";
        description = "Log aggregation store";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Monitoring";
        health.path = "/ready";
      };
    };
  }
