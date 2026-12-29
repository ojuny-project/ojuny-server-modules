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
      # @option widget = "switch"; label = "Enable @name@"; group = "Miniflux"; description = "Run the Miniflux RSS feed reader.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Miniflux"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "miniflux";

      # @option widget = "spin"; label = "HTTP port"; group = "Miniflux"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8080;

      # @option widget = "dropdown"; label = "Exposure"; group = "Miniflux"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "miniflux";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "miniflux";

      # @option widget = "text"; label = "Admin username"; group = "Access"; advanced = true;
      ojuny.@optionPath@.admin_username = "admin";

      # @option widget = "text"; label = "Admin credentials file"; group = "Access"; advanced = true;
      ojuny.@optionPath@.admin_credentials_file = "/var/lib/ojuny/miniflux/admin.env";

      # @option widget = "switch"; label = "Generate admin credentials"; group = "Access"; description = "Generate the admin credentials file when it is missing.";
      ojuny.@optionPath@.generate_admin_credentials = true;
    };
  };
}
