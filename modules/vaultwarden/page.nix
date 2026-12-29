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
      # @option widget = "switch"; label = "Enable @name@"; group = "Vaultwarden"; description = "Run the Bitwarden-compatible password vault.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Vaultwarden"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8222;

      # @option widget = "text"; label = "Subdomain"; group = "Vaultwarden"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "vaultwarden";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Vaultwarden"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Allow signups"; group = "Vaultwarden"; description = "Allow new user accounts to register from the web vault.";
      ojuny.@optionPath@.signups_allowed = false;

      # @option widget = "text"; label = "Admin token file"; group = "Access"; advanced = true; description = "Environment file containing ADMIN_TOKEN for the admin page.";
      ojuny.@optionPath@.admin_token_file = "/var/lib/ojuny/vaultwarden/admin.env";

      # @option widget = "switch"; label = "Generate admin token"; group = "Access"; description = "Generate a random ADMIN_TOKEN when the file does not contain one.";
      ojuny.@optionPath@.generate_admin_token = true;

      # @option widget = "switch"; label = "Use PostgreSQL"; group = "Database"; description = "Store the vault in the local PostgreSQL service instead of SQLite.";
      ojuny.@optionPath@.use_postgresql = false;
    };
  };
}
