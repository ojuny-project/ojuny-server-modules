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
      # @option widget = "switch"; label = "Enable @name@"; group = "Open WebUI"; description = "Run Open WebUI for Ollama and compatible LLM APIs.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Open WebUI"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3080;

      # @option widget = "text"; label = "Subdomain"; group = "Open WebUI"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "open-webui";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Open WebUI"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Ollama URL"; group = "Ollama"; advanced = true; description = "Optional Ollama API URL. Leave empty to use the local ollama module port on loopback.";
      ojuny.@optionPath@.ollama_url = "";

      # @option widget = "text"; label = "Secret file"; group = "Access"; advanced = true; description = "Environment file containing WEBUI_SECRET_KEY.";
      ojuny.@optionPath@.secret_file = "/var/lib/ojuny/open-webui/webui.env";

      # @option widget = "switch"; label = "Allow signups"; group = "Access"; advanced = true;
      ojuny.@optionPath@.enable_signup = true;
    };
  };
}
