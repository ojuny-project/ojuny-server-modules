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
      # @option widget = "switch"; label = "Enable @name@"; group = "Umami"; description = "Run the privacy-friendly Umami web analytics service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Umami"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3005;

      # @option widget = "text"; label = "Subdomain"; group = "Umami"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "umami";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Umami"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Base path"; group = "Umami"; advanced = true; description = "Optional subdirectory prefix when hosted below the domain root.";
      ojuny.@optionPath@.base_path = "";

      # @option widget = "text"; label = "Application secret file"; group = "Access"; advanced = true;
      ojuny.@optionPath@.app_secret_file = "/var/lib/ojuny/umami/app-secret";

      # @option widget = "switch"; label = "Generate secret"; group = "Access"; description = "Generate a random application secret when the secret file is empty.";
      ojuny.@optionPath@.generate_secret = true;

      # @option widget = "text"; label = "Database URL"; group = "Database"; advanced = true; nullable = true; description = "Optional PostgreSQL connection URL. Leave empty to use the local PostgreSQL database.";
      ojuny.@optionPath@.database_url = null;
    };
  };
}
