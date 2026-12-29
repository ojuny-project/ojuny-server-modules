{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "woodpecker-agent: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "woodpecker-agent";
    resolvedOptionPath = if optionPath != null then optionPath else "woodpecker_agent";
    cfg = config.ojuny.${resolvedOptionPath};
    serverConfig = config.ojuny.woodpecker_server or { };
    serverAddress =
      if cfg.server_address != null then
        cfg.server_address
      else
        "127.0.0.1:${toString (serverConfig.grpc_port or 9000)}";
    dockerBackend = cfg.backend == "docker";
    localPath = with pkgs; [
      bash
      coreutils
      git
      git-lfs
      gnutar
      gzip
      nix
      unzip
      xz
    ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a Woodpecker CI agent for the configured server.";
      };

      server_address = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Woodpecker gRPC address. When null, the local woodpecker-server gRPC address is used.";
      };

      backend = lib.mkOption {
        type = lib.types.enum [
          "local"
          "docker"
        ];
        default = "local";
        description = "Pipeline execution backend.";
      };

      max_workflows = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Maximum number of concurrent workflows handled by the agent.";
      };

      agent_secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/woodpecker/agent-secret.env";
        description = "Shared environment file containing WOODPECKER_AGENT_SECRET.";
      };

      docker_host = lib.mkOption {
        type = lib.types.str;
        default = "unix:///var/run/docker.sock";
        description = "Docker daemon socket used by the docker backend.";
      };

      extra_environment = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Additional non-secret agent environment variables.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || (serverConfig.enable or false);
          message = "Woodpecker agent requires an enabled woodpecker-server page.";
        }
      ];

      virtualisation.docker.enable = lib.mkIf (cfg.enable && dockerBackend) true;

      services.woodpecker-agents.agents.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        environment = {
          WOODPECKER_SERVER = serverAddress;
          WOODPECKER_BACKEND = cfg.backend;
          WOODPECKER_MAX_WORKFLOWS = toString cfg.max_workflows;
          WOODPECKER_AGENT_NAME = resolvedName;
        }
        // lib.optionalAttrs dockerBackend {
          DOCKER_HOST = cfg.docker_host;
        }
        // cfg.extra_environment;
        environmentFile = [ cfg.agent_secret_file ];
        extraGroups = lib.optionals dockerBackend [ "docker" ];
        path = if dockerBackend then [ ] else localPath;
      };

      systemd.services."woodpecker-agent-${resolvedName}" = lib.mkIf cfg.enable {
        requires = [ "ojuny-woodpecker-secrets.service" ];
        after = [ "ojuny-woodpecker-secrets.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Woodpecker CI agent";
        description = "Pipeline execution agent for Woodpecker CI";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
