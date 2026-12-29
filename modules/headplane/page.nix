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
      # @option widget = "switch"; label = "Enable @name@"; group = "Headplane";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Headplane"; min = 1; max = 65535; description = "Headplane web interface port.";
      ojuny.@optionPath@.port = 3006;

      # @option widget = "text"; label = "Subdomain"; group = "Headplane"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "headplane";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Headplane"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Base URL"; group = "Headplane"; advanced = true; nullable = true; description = "Optional explicit public base URL used for OIDC callbacks.";
      ojuny.@optionPath@.base_url = null;

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true; description = "Persistent Headplane data directory.";
      ojuny.@optionPath@.data_path = "/var/lib/ojuny/headplane";

      # @option widget = "text"; label = "Cookie secret file"; group = "Secrets"; advanced = true; description = "File containing the 32-character Headplane cookie secret.";
      ojuny.@optionPath@.cookie_secret_file = "/var/lib/ojuny/headplane/cookie-secret";

      # @option widget = "switch"; label = "Generate cookie secret"; group = "Secrets"; advanced = true; description = "Generate the cookie secret file when it is missing or invalid.";
      ojuny.@optionPath@.generate_cookie_secret = true;

      # @option widget = "text"; label = "Headscale URL"; group = "Headscale"; advanced = true; nullable = true; description = "Optional Headscale HTTP API URL. Defaults to the local Headscale loopback port.";
      ojuny.@optionPath@.headscale_url = null;

      # @option widget = "text"; label = "Headscale API key file"; group = "Headscale"; advanced = true; nullable = true; description = "Optional file containing a Headscale API key for OIDC, proxy authentication or the agent.";
      ojuny.@optionPath@.headscale_api_key_file = null;

      # @option widget = "switch"; label = "Enable agent"; group = "Headscale"; advanced = true; description = "Run the Headplane agent for node metadata. Requires a Headscale API key file.";
      ojuny.@optionPath@.enable_agent = false;
    };
  };
}
