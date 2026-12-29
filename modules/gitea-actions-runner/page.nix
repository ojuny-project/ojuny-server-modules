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
      # @option widget = "switch"; label = "Enable Gitea Actions runner"; group = "Gitea runner"; description = "Run a Gitea Actions runner instance.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Instance name"; group = "Gitea runner"; advanced = true;
      ojuny.@optionPath@.instance_name = "default";

      # @option widget = "text"; label = "Runner name"; group = "Gitea runner";
      ojuny.@optionPath@.runner_name = "ojuny-runner";

      # @option widget = "text"; label = "Gitea URL"; group = "Connection"; nullable = true; description = "Base URL of Gitea. Empty derives it from the gitea module.";
      ojuny.@optionPath@.server_url = "";

      # @option widget = "text"; label = "Token file"; group = "Secrets"; description = "File containing only the runner registration token.";
      ojuny.@optionPath@.token_file = "/var/lib/ojuny/gitea-actions-runner/token";

      # @option widget = "list"; label = "Runner labels"; itemLabel = "Label"; addLabel = "Add label"; group = "Runner"; description = "Labels such as ubuntu-latest:docker://node:20-bookworm or native:host.";
      ojuny.@optionPath@.labels = [ "ubuntu-latest:docker://node:20-bookworm" ];
    };
  };
}
