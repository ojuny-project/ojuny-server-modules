{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gitlab-runner: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gitlab-runner";
    resolvedOptionPath = if optionPath != null then optionPath else "gitlab_runner";
    cfg = config.ojuny.${resolvedOptionPath};
    gitlab = config.ojuny.gitlab or { };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a GitLab CI runner.";
      };

      runner_name = lib.mkOption {
        type = lib.types.str;
        default = "default";
        description = "Runner service key used by the GitLab runner module.";
      };

      token_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/gitlab-runner/token.env";
        description = "Environment file containing CI_SERVER_URL and CI_SERVER_TOKEN.";
      };

      executor = lib.mkOption {
        type = lib.types.enum [
          "docker"
          "shell"
        ];
        default = "docker";
        description = "Runner executor.";
      };

      docker_image = lib.mkOption {
        type = lib.types.str;
        default = "docker:stable";
        description = "Default Docker image for the Docker executor.";
      };

      docker_privileged = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Docker executor jobs in privileged containers.";
      };

      tags = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "docker" ];
        description = "Runner tags used to route jobs.";
      };

      concurrent = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Maximum number of concurrent jobs.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = (gitlab.enable or false);
          message = "ojuny.${resolvedOptionPath}.enable requires the gitlab module to be enabled.";
        }
        {
          assertion = cfg.token_file != "";
          message = "ojuny.${resolvedOptionPath}.token_file must not be empty.";
        }
        {
          assertion = cfg.executor != "docker" || cfg.docker_image != "";
          message = "ojuny.${resolvedOptionPath}.docker_image must be set for the docker executor.";
        }
      ];

      users.users.gitlab-runner = {
        isSystemUser = true;
        group = "gitlab-runner";
        home = "/var/lib/gitlab-runner";
      };
      users.groups.gitlab-runner = { };

      systemd.tmpfiles.rules = [
        "d ${builtins.dirOf cfg.token_file} 0750 gitlab-runner gitlab-runner -"
      ];

      virtualisation.docker.enable = lib.mkDefault (cfg.executor == "docker");

      services.gitlab-runner = {
        enable = true;
        settings.concurrent = cfg.concurrent;
        services.${cfg.runner_name} = {
          authenticationTokenConfigFile = cfg.token_file;
          executor = cfg.executor;
          dockerImage = if cfg.executor == "docker" then cfg.docker_image else null;
          dockerPrivileged = cfg.docker_privileged;
          tagList = cfg.tags;
        };
      };

      systemd.services.gitlab-runner.serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = lib.mkForce "gitlab-runner";
        Group = lib.mkForce "gitlab-runner";
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "GitLab runner";
        description = "CI runner for GitLab jobs";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
