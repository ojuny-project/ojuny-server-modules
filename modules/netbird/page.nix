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
      # @option widget = "switch"; label = "Enable @name@"; group = "NetBird"; description = "Run the NetBird control server and optional client.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "NetBird"; description = "Subdomain label for the NetBird dashboard and APIs.";
      ojuny.@optionPath@.host_name = "netbird";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Web port"; group = "NetBird"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8090;

      # @option widget = "text"; label = "OIDC issuer"; group = "Identity"; description = "OIDC issuer URL from Keycloak or Authelia.";
      ojuny.@optionPath@.oidc_issuer = "";

      # @option widget = "text"; label = "OIDC discovery endpoint"; group = "Identity"; advanced = true; description = "Optional override for the OIDC discovery URL.";
      ojuny.@optionPath@.oidc_config_endpoint = "";

      # @option widget = "text"; label = "OIDC client ID"; group = "Identity";
      ojuny.@optionPath@.oidc_client_id = "netbird";

      # @option widget = "text"; label = "OIDC audience"; group = "Identity";
      ojuny.@optionPath@.oidc_audience = "netbird";

      # @option widget = "text"; label = "OIDC scopes"; group = "Identity";
      ojuny.@optionPath@.oidc_scopes = "openid profile email";

      # @option widget = "switch"; label = "Run bundled coturn"; group = "TURN"; description = "Disable when another module manages coturn on this host.";
      ojuny.@optionPath@.coturn_enable = true;

      # @option widget = "spin"; label = "TURN port"; group = "TURN"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.turn_port = 3478;

      # @option widget = "switch"; label = "Run local client"; group = "Client"; description = "Run a NetBird client daemon on this host.";
      ojuny.@optionPath@.client_enable = false;

      # @option widget = "spin"; label = "Client WireGuard port"; group = "Client"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.client_port = 51820;

      # @option widget = "text"; label = "Client interface"; group = "Client"; advanced = true;
      ojuny.@optionPath@.client_interface = "wt0";

      # @option widget = "text"; label = "Setup key file"; group = "Client"; advanced = true; nullable = true;
      ojuny.@optionPath@.setup_key_file = null;
    };
  };
}
