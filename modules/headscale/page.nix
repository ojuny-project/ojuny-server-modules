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
      # @option widget = "switch"; label = "Enable @name@"; group = "Headscale";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Headscale"; min = 1; max = 65535; description = "Headscale HTTP API port.";
      ojuny.@optionPath@.port = 8087;

      # @option widget = "text"; label = "Subdomain"; group = "Headscale"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "headscale";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Headscale"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Client server URL"; group = "Headscale"; advanced = true; nullable = true; description = "Optional explicit URL that Tailscale clients use to reach Headscale.";
      ojuny.@optionPath@.server_url = null;

      # @option widget = "text"; label = "MagicDNS base domain"; group = "Headscale"; advanced = true; nullable = true; description = "MagicDNS base domain. Defaults to tailnet.<domain>.";
      ojuny.@optionPath@.base_domain = null;

      # @option widget = "text"; label = "OIDC issuer"; group = "Authentication"; advanced = true; nullable = true; description = "Optional OpenID Connect issuer URL.";
      ojuny.@optionPath@.oidc_issuer = null;

      # @option widget = "text"; label = "OIDC client ID"; group = "Authentication"; advanced = true; nullable = true; description = "OpenID Connect client ID. Required when the issuer is set.";
      ojuny.@optionPath@.oidc_client_id = null;

      # @option widget = "text"; label = "OIDC client secret file"; group = "Authentication"; advanced = true; nullable = true; description = "Optional file containing the OpenID Connect client secret.";
      ojuny.@optionPath@.oidc_client_secret_file = null;
    };
  };
}
