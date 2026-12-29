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
      # @option widget = "switch"; label = "Enable @name@"; group = "Ollama"; description = "Run the Ollama local LLM runtime.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Ollama"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 11434;

      # @option widget = "text"; label = "Subdomain"; group = "Ollama"; description = "Subdomain label when the API is exposed through the proxy.";
      ojuny.@optionPath@.host_name = "ollama";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Ollama"; choices = [ "local" "direct" "proxy" ]; description = "Expose the API locally, directly on all interfaces or through the proxy.";
      ojuny.@optionPath@.expose = "local";

      # @option widget = "list"; label = "Models"; itemLabel = "Model"; addLabel = "Add model"; group = "Models"; description = "Models to pull on service start, for example llama3.2 or qwen2.5:7b.";
      ojuny.@optionPath@.load_models = [ ];

      # @option widget = "switch"; label = "Sync models"; group = "Models"; advanced = true; description = "Remove installed models that are not listed in Models.";
      ojuny.@optionPath@.sync_models = false;
    };
  };
}
