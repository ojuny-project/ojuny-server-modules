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
      # @option widget = "switch"; label = "Enable @name@"; group = "Woodpecker agent"; description = "Run a Woodpecker CI agent for the configured server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Server address"; group = "Woodpecker agent"; advanced = true; nullable = true; description = "Woodpecker gRPC address. Leave empty to use the local woodpecker-server gRPC port.";
      ojuny.@optionPath@.server_address = null;

      # @option widget = "dropdown"; label = "Backend"; group = "Woodpecker agent"; choices = [ "local" "docker" ]; description = "Pipeline execution backend.";
      ojuny.@optionPath@.backend = "local";

      # @option widget = "spin"; label = "Max workflows"; group = "Woodpecker agent"; min = 1; max = 64;
      ojuny.@optionPath@.max_workflows = 1;

      # @option widget = "text"; label = "Agent secret file"; group = "Secrets"; advanced = true; description = "Shared environment file containing WOODPECKER_AGENT_SECRET.";
      ojuny.@optionPath@.agent_secret_file = "/var/lib/ojuny/woodpecker/agent-secret.env";

      # @option widget = "text"; label = "Docker host"; group = "Woodpecker agent"; advanced = true; description = "Docker daemon socket used by the docker backend.";
      ojuny.@optionPath@.docker_host = "unix:///var/run/docker.sock";
    };
  };
}
