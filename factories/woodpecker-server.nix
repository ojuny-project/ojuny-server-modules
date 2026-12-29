{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "woodpecker-server: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "woodpecker-server";
    resolvedOptionPath = if optionPath != null then optionPath else "woodpecker_server";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl = if hasPublicHost then "https://${cfg.public_host}" else "http://${fqdn}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    secretDir = "/var/lib/ojuny/woodpecker";
    agentSecretFile = "${secretDir}/agent-secret.env";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Woodpecker CI server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Woodpecker web and API listener port.";
      };

      grpc_port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "Agent gRPC listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "woodpecker";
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
        description = "Expose Woodpecker directly or through the reverse proxy.";
      };

      open = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow any user from the configured forge to sign in.";
      };

      admins = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Forge user logins granted Woodpecker administrator access.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Environment file containing forge OAuth and additional server settings.";
      };

      extra_environment = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional non-secret Woodpecker server environment variables.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.users.woodpecker = lib.mkIf cfg.enable {
        isSystemUser = true;
        group = "woodpecker";
        home = "/var/lib/woodpecker-server";
      };

      users.groups.woodpecker = lib.mkIf cfg.enable { };

      services.postgresql = lib.mkIf cfg.enable {
        enable = true;
        ensureDatabases = [ "woodpecker" ];
        ensureUsers = [
          {
            name = "woodpecker";
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${secretDir} 0700 root root -"
      ];

      systemd.services.ojuny-woodpecker-secrets = lib.mkIf cfg.enable {
        description = "Generate the Woodpecker shared agent and gRPC secrets";
        wantedBy = [ "multi-user.target" ];
        before = [ "woodpecker-server.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg agentSecretFile}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^WOODPECKER_AGENT_SECRET=' "$file"; then
            printf 'WOODPECKER_AGENT_SECRET=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
          if ! grep -q '^WOODPECKER_GRPC_SECRET=' "$file"; then
            printf 'WOODPECKER_GRPC_SECRET=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
        '';
      };

      services.woodpecker-server = lib.mkIf cfg.enable {
        enable = true;
        environmentFile = [
          agentSecretFile
        ]
        ++ lib.optional (cfg.environment_file != null) cfg.environment_file;
        environment = {
          WOODPECKER_HOST = baseUrl;
          WOODPECKER_SERVER_ADDR = "${bindAddress}:${toString cfg.port}";
          WOODPECKER_GRPC_ADDR = "0.0.0.0:${toString cfg.grpc_port}";
          WOODPECKER_OPEN = lib.boolToString cfg.open;
          WOODPECKER_ADMIN = lib.concatStringsSep "," cfg.admins;
          WOODPECKER_DATABASE_DRIVER = "postgres";
          WOODPECKER_DATABASE_DATASOURCE = "postgres://woodpecker@localhost/woodpecker?host=/run/postgresql&sslmode=disable";
        }
        // cfg.extra_environment;
      };

      systemd.services.woodpecker-server = lib.mkIf cfg.enable {
        requires = [
          "postgresql.target"
          "ojuny-woodpecker-secrets.service"
        ];
        after = [
          "postgresql.target"
          "ojuny-woodpecker-secrets.service"
        ];
        serviceConfig = {
          DynamicUser = lib.mkForce false;
          User = "woodpecker";
          Group = "woodpecker";
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Woodpecker CI";
        description = "SCM-integrated continuous integration server";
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
