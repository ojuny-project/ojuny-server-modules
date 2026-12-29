{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "forgejo-runner: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "forgejo-runner";
    resolvedOptionPath = if optionPath != null then optionPath else "forgejo_runner";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    derivedServerUrl = "http://forgejo.${serviceDomain}/";
    serverUrl = if cfg.server_url != "" then cfg.server_url else derivedServerUrl;
    forgejo = config.ojuny.forgejo or { };
    usesDocker = lib.any (label: lib.hasInfix ":docker" label) cfg.labels;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a Forgejo Actions runner.";
      };

      instance_name = lib.mkOption {
        type = lib.types.str;
        default = "default";
        description = "Systemd and Forgejo runner instance name.";
      };

      server_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Base URL of Forgejo. Empty derives it from the forgejo module.";
      };

      runner_uuid = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "UUID of the registered Forgejo Actions runner.";
      };

      token_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/forgejo-runner/token";
        description = "File containing the runner token.";
      };

      labels = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "docker:docker://node:20-bookworm" ];
        description = "Runner labels mapping CI labels to Docker images or host.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.runner_uuid != "";
          message = "ojuny.${resolvedOptionPath}.runner_uuid must be set to the registered runner UUID.";
        }
        {
          assertion = cfg.labels != [ ];
          message = "ojuny.${resolvedOptionPath}.labels must not be empty.";
        }
        {
          assertion = (forgejo.enable or false);
          message = "ojuny.${resolvedOptionPath}.enable requires the forgejo module to be enabled.";
        }
      ];

      virtualisation.docker.enable = lib.mkDefault usesDocker;

      services.forgejo-runner.instances.${cfg.instance_name} = {
        enable = true;
        settings = {
          runner.labels = cfg.labels;
          server.connections.default = {
            url = serverUrl;
            uuid = cfg.runner_uuid;
          };
        };
        secrets.server.connections.default.token_url = cfg.token_file;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Forgejo runner";
        description = "CI runner for Forgejo Actions";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
