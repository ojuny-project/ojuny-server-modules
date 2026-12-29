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
      # @option widget = "switch"; label = "Enable @name@"; group = "Keycloak"; description = "Run Keycloak as the identity and access management server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Keycloak"; min = 1; max = 65535; description = "Keycloak HTTP port.";
      ojuny.@optionPath@.port = 8082;

      # @option widget = "text"; label = "Subdomain"; group = "Keycloak"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "keycloak";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public FQDN used to build issuer URLs.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Keycloak"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Admin password file"; group = "Secrets"; advanced = true; description = "Environment file containing KC_BOOTSTRAP_ADMIN_PASSWORD.";
      ojuny.@optionPath@.admin_password_file = "/var/lib/ojuny/keycloak/admin.env";
    };
  };
}
