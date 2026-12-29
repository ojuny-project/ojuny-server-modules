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
      # @option widget = "switch"; label = "Enable @name@"; group = "Typesense"; description = "Run the shared Typesense search backend.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "API port"; group = "Typesense"; min = 1; max = 65535; description = "Typesense HTTP API port.";
      ojuny.@optionPath@.port = 8108;

      # @option widget = "text"; label = "Subdomain"; group = "Typesense"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "typesense";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with TLS.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Typesense"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "API key file"; group = "Access"; advanced = true; description = "File containing the Typesense admin API key.";
      ojuny.@optionPath@.api_key_file = "/var/lib/ojuny/typesense/api-key";

      # @option widget = "switch"; label = "Generate API key"; group = "Access"; description = "Generate a random API key when the key file is empty.";
      ojuny.@optionPath@.generate_api_key = true;
    };
  };
}
