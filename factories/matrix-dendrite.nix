{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "matrix-dendrite: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "matrix-dendrite";
    resolvedOptionPath = if optionPath != null then optionPath else "matrix_dendrite";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Dendrite Matrix homeserver.";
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
        description = "Dendrite HTTP client and federation port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Dendrite directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow open user registration without an invitation.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.matrix_dendrite.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.dendrite = {
        enable = true;
        httpPort = cfg.port;
        settings = {
          global = {
            server_name = cfg.server_name;
            private_key = "/var/lib/dendrite/matrix_key.pem";
          };
          client_api.registration_disabled = !cfg.allow_registration;
        };
      };

      systemd.services.dendrite.preStart = ''
        if [ ! -s /var/lib/dendrite/matrix_key.pem ]; then
          ${pkgs.dendrite}/bin/generate-keys --private-key /var/lib/dendrite/matrix_key.pem
        fi
      '';

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Matrix Dendrite";
        description = "Go-based Matrix homeserver";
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
