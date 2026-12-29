{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "matrix-synapse: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "matrix-synapse";
    resolvedOptionPath = if optionPath != null then optionPath else "matrix_synapse";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    baseUrl =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Synapse Matrix homeserver.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "matrix";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      server_name = lib.mkOption {
        type = lib.types.str;
        default = "matrix.lan";
        description = "Public Matrix server name used in user IDs. Change this to the reachable domain.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8008;
        description = "Synapse HTTP client and federation port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Synapse directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow users to register without an invitation.";
      };

      max_upload_size = lib.mkOption {
        type = lib.types.str;
        default = "50M";
        description = "Maximum media upload size, for example 50M.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "matrix_synapse";
        description = "PostgreSQL database name.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "matrix_synapse";
        description = "PostgreSQL role owning the Synapse database.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/matrix-synapse";
        description = "Synapse state directory.";
      };

      redis_enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Use the shared Redis service for Synapse caching and worker replication.";
      };

      redis_host = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Redis host.";
      };

      redis_port = lib.mkOption {
        type = lib.types.port;
        default = 6379;
        description = "Redis port.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.matrix_synapse.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "matrix-synapse requires the shared PostgreSQL service to be enabled.";
        }
        {
          assertion =
            !cfg.redis_enable || lib.any (server: server.enable) (lib.attrValues config.services.redis.servers);
          message = "matrix-synapse with redis_enable requires the shared Redis service to be enabled.";
        }
      ];

      services.postgresql = {
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_user;
            ensureDBOwnership = true;
          }
        ];
      };

      services.matrix-synapse = {
        enable = true;
        dataDir = cfg.data_dir;
        settings = {
          server_name = cfg.server_name;
          public_baseurl = baseUrl;
          enable_registration = cfg.allow_registration;
          max_upload_size = cfg.max_upload_size;
          listeners = [
            {
              port = cfg.port;
              bind_addresses = [ bindAddress ];
              tls = false;
              type = "http";
              x_forwarded = cfg.expose == "proxy";
              resources = [
                {
                  names = [
                    "client"
                    "federation"
                  ];
                  compress = false;
                }
              ];
            }
          ];
          database = {
            name = "psycopg2";
            args = {
              database = cfg.database_name;
              user = cfg.database_user;
              host = "/run/postgresql";
            };
          };
        }
        // lib.optionalAttrs cfg.redis_enable {
          redis = {
            enabled = true;
            host = cfg.redis_host;
            port = cfg.redis_port;
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Matrix Synapse";
        description = "Reference Matrix homeserver";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/_matrix/client/versions";
      };
    };
  }
