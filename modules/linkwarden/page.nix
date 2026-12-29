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
      # @option widget = "switch"; label = "Enable @name@"; group = "Linkwarden"; description = "Run Linkwarden as a collaborative bookmark and archive manager.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Linkwarden"; min = 1; max = 65535; description = "Linkwarden HTTP port.";
      ojuny.@optionPath@.port = 3004;

      # @option widget = "text"; label = "Subdomain"; group = "Linkwarden"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "linkwarden";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public FQDN used for authentication callbacks.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Linkwarden"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Allow registration"; group = "Access"; description = "Allow new users to register.";
      ojuny.@optionPath@.allow_registration = false;

      # @option widget = "switch"; label = "Allow private network access"; group = "Archiving"; advanced = true; description = "Allow archiving pages hosted on private network addresses.";
      ojuny.@optionPath@.allow_private_network_access = true;

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; description = "Environment file containing NEXTAUTH_SECRET.";
      ojuny.@optionPath@.environment_file = "/var/lib/ojuny/linkwarden/linkwarden.env";
    };
  };
}
