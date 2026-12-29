{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "matrix-tuwunel: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "matrix-tuwunel";
    resolvedOptionPath = if optionPath != null then optionPath else "matrix_tuwunel";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the lightweight Tuwunel Matrix homeserver.";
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
        default = 6167;
        description = "Tuwunel HTTP client and federation port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Tuwunel directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow new Matrix accounts to register.";
      };

      allow_federation = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Federate with other Matrix homeservers.";
      };

      max_request_size = lib.mkOption {
        type = lib.types.ints.positive;
        default = 20000000;
        description = "Maximum request size in bytes.";
      };

      state_directory = lib.mkOption {
        type = lib.types.str;
        default = "tuwunel";
        description = "Directory name under /var/lib for the embedded database.";
      };

      trusted_servers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "matrix.org" ];
        description = "Servers used to fetch public keys from other homeservers.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.matrix_tuwunel.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.matrix-tuwunel = {
        enable = true;
        stateDirectory = cfg.state_directory;
        settings.global = {
          server_name = cfg.server_name;
          address = [ bindAddress ];
          port = [ cfg.port ];
          allow_registration = cfg.allow_registration;
          allow_federation = cfg.allow_federation;
          max_request_size = cfg.max_request_size;
          trusted_servers = cfg.trusted_servers;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Matrix Tuwunel";
        description = "Lightweight Rust Matrix homeserver";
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
