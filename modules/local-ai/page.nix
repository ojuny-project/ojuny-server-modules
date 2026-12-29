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
      # @option widget = "switch"; label = "Enable @name@"; group = "LocalAI"; description = "Run LocalAI as a local model inference API server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "LocalAI"; min = 1; max = 65535; description = "LocalAI HTTP API port.";
      ojuny.@optionPath@.port = 8088;

      # @option widget = "text"; label = "Subdomain"; group = "LocalAI"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "local-ai";

      # @option widget = "dropdown"; label = "Exposure"; group = "LocalAI"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true; description = "LocalAI configuration and state directory.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/local-ai";

      # @option widget = "text"; label = "Models directory"; group = "Storage"; description = "Directory containing LocalAI model files and model definitions.";
      ojuny.@optionPath@.models_dir = "/var/lib/ojuny/local-ai/models";

      # @option widget = "spin"; label = "Threads"; group = "Runtime"; min = 1; advanced = true; description = "Number of inference threads.";
      ojuny.@optionPath@.threads = 1;

      # @option widget = "spin"; label = "Parallel requests"; group = "Runtime"; min = 1; advanced = true; description = "Number of parallel inference requests.";
      ojuny.@optionPath@.parallel_requests = 1;

      # @option widget = "dropdown"; label = "Log level"; group = "Runtime"; choices = [ "error" "warn" "info" "debug" "trace" ]; advanced = true; description = "LocalAI log level.";
      ojuny.@optionPath@.log_level = "warn";

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "Runtime"; advanced = true; description = "Extra command line arguments passed to LocalAI.";
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
