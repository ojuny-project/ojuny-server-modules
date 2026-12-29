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
      # @option widget = "switch"; label = "Enable Forgejo runner"; group = "Forgejo runner"; description = "Run a Forgejo Actions runner.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Instance name"; group = "Forgejo runner"; advanced = true;
      ojuny.@optionPath@.instance_name = "default";

      # @option widget = "text"; label = "Forgejo URL"; group = "Connection"; nullable = true; description = "Base URL of Forgejo. Empty derives it from the forgejo module.";
      ojuny.@optionPath@.server_url = "";

      # @option widget = "text"; label = "Runner UUID"; group = "Connection"; description = "UUID of the registered Forgejo Actions runner.";
      ojuny.@optionPath@.runner_uuid = "";

      # @option widget = "text"; label = "Token file"; group = "Secrets"; description = "File containing only the runner token.";
      ojuny.@optionPath@.token_file = "/var/lib/ojuny/forgejo-runner/token";

      # @option widget = "list"; label = "Runner labels"; itemLabel = "Label"; addLabel = "Add label"; group = "Runner"; description = "Labels such as ubuntu-latest:docker://node:20-bookworm or native:host.";
      ojuny.@optionPath@.labels = [ "docker:docker://node:20-bookworm" ];
    };
  };
}
