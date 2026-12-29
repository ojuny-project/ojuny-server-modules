# @server-module repo=@repo@ input=@input@ id=@id@ rev=@rev@ backendVersion=@backendVersion@

{ inputs, ... }:
{
  flake.modules.nixos.@moduleName@ = {
    imports = [
      (inputs.@input@.lib.@factory@ {
        name = "@name@";
        optionPath = "@optionRoot@";
        instance = @instance@;
      })
    ];

    config = {
      # @option widget = "switch"; label = "Enable GitLab runner"; group = "GitLab runner"; description = "Run a GitLab CI runner.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Runner name"; group = "GitLab runner"; advanced = true;
      ojuny.@optionPath@.runner_name = "default";

      # @option widget = "text"; label = "Token environment file"; group = "Secrets"; description = "File with CI_SERVER_URL and CI_SERVER_TOKEN.";
      ojuny.@optionPath@.token_file = "/var/lib/ojuny/gitlab-runner/token.env";

      # @option widget = "dropdown"; label = "Executor"; group = "Runner"; choices = [ "docker" "shell" ];
      ojuny.@optionPath@.executor = "docker";

      # @option widget = "text"; label = "Docker image"; group = "Runner"; advanced = true;
      ojuny.@optionPath@.docker_image = "docker:stable";

      # @option widget = "switch"; label = "Privileged Docker"; group = "Runner"; advanced = true;
      ojuny.@optionPath@.docker_privileged = false;

      # @option widget = "list"; label = "Tags"; itemLabel = "Tag"; addLabel = "Add tag"; group = "Runner";
      ojuny.@optionPath@.tags = [ "docker" ];

      # @option widget = "spin"; label = "Concurrent jobs"; group = "Runner"; min = 1; max = 64; advanced = true;
      ojuny.@optionPath@.concurrent = 1;
    };
  };
}
