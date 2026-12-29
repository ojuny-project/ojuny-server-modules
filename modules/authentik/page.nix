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
      # @option widget = "switch"; label = "Enable @name@"; group = "Authentik"; description = "Run the Authentik identity provider server and worker.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Authentik"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 9000;

      # @option widget = "text"; label = "Subdomain"; group = "Authentik"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "authentik";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Authentik"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Image"; group = "Authentik"; advanced = true;
      ojuny.@optionPath@.image = "ghcr.io/goauthentik/server:2026.5.6";

      # @option widget = "text"; label = "State directory"; group = "Authentik"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/authentik";

      # @option widget = "spin"; label = "PostgreSQL port"; group = "Database"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.database_port = 5432;
    };
  };
}
