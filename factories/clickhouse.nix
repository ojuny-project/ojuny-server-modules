{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "clickhouse: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "clickhouse";
    resolvedOptionPath = if optionPath != null then optionPath else "clickhouse";
    cfg = config.ojuny.${resolvedOptionPath};
    listenHost = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";

    usersConfig =
      if cfg.default_user_password_sha256 != "" then
        {
          users.default = {
            password_sha256_hex = cfg.default_user_password_sha256;
          };
        }
      else
        { };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the ClickHouse column-oriented analytics database.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "clickhouse";
        description = "Subdomain label for the HTTP interface. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8123;
        description = "ClickHouse HTTP port.";
      };

      tcp_port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "ClickHouse native TCP port.";
      };

      metrics_port = lib.mkOption {
        type = lib.types.port;
        default = 9363;
        description = "Loopback Prometheus metrics port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the ClickHouse HTTP interface directly or through the reverse proxy.";
      };

      default_user_password_sha256 = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional SHA-256 hex password hash for the default ClickHouse user. Empty keeps the local-only default account without a password.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.clickhouse.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.clickhouse = {
        enable = true;
        serverConfig = {
          listen_host = listenHost;
          http_port = cfg.port;
          tcp_port = cfg.tcp_port;
          path = "/var/lib/clickhouse/";
          tmp_path = "/var/lib/clickhouse/tmp/";
          user_files_path = "/var/lib/clickhouse/user_files/";
          format_schema_path = "/var/lib/clickhouse/format_schemas/";
          logger = {
            level = "warning";
            console = true;
          };
          prometheus = {
            endpoint = "/metrics";
            port = cfg.metrics_port;
            events = true;
            errors = true;
            asynchronous_metrics = true;
            status_info = true;
            metrics = true;
          };
        };
        usersConfig = usersConfig;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "ClickHouse";
        description = "Column-oriented analytics database";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Databases";
        health.path = "/ping";
      };
    };
  }
