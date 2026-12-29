{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gitea-actions-runner: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gitea-actions-runner";
    resolvedOptionPath = if optionPath != null then optionPath else "gitea_actions_runner";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    derivedServerUrl = "http://gitea.${serviceDomain}/";
    serverUrl = if cfg.server_url != "" then cfg.server_url else derivedServerUrl;
    gitea = config.ojuny.gitea or { };
    usesDocker = lib.any (label: lib.hasInfix ":docker" label) cfg.labels;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a Gitea Actions runner.";
      };

      instance_name = lib.mkOption {
        type = lib.types.str;
        default = "default";
        description = "Systemd runner instance name.";
      };

      runner_name = lib.mkOption {
        type = lib.types.str;
        default = "ojuny-runner";
        description = "Runner name shown in Gitea.";
      };

      server_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Base URL of Gitea. Empty derives it from the gitea module.";
      };

      token_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/gitea-actions-runner/token";
        description = "File containing the runner registration token.";
      };

      labels = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "ubuntu-latest:docker://node:20-bookworm" ];
        description = "Runner labels mapping CI labels to Docker images or host.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.labels != [ ];
          message = "ojuny.${resolvedOptionPath}.labels must not be empty.";
        }
        {
          assertion = (gitea.enable or false);
          message = "ojuny.${resolvedOptionPath}.enable requires the gitea module to be enabled.";
        }
      ];

      virtualisation.docker.enable = lib.mkDefault usesDocker;

      services.gitea-actions-runner.instances.${cfg.instance_name} = {
        enable = true;
        name = cfg.runner_name;
        url = serverUrl;
        tokenFile = cfg.token_file;
        labels = cfg.labels;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Gitea Actions Runner";
        description = "CI runner for Gitea Actions";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
