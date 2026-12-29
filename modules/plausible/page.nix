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
      # @option widget = "switch"; label = "Enable Plausible"; group = "Plausible";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Plausible";
      ojuny.@optionPath@.host_name = "plausible";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Plausible"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8000;

      # @option widget = "text"; label = "Secret key file"; group = "Plausible"; advanced = true;
      ojuny.@optionPath@.secret_key_file = "/var/lib/ojuny/plausible/secret-key-base";

      # @option widget = "text"; label = "Admin email"; group = "Admin"; nullable = true;
      ojuny.@optionPath@.admin_email = null;

      # @option widget = "text"; label = "Admin name"; group = "Admin";
      ojuny.@optionPath@.admin_name = "Admin";

      # @option widget = "text"; label = "Admin password hash file"; group = "Admin"; nullable = true;
      ojuny.@optionPath@.admin_password_hash_file = null;

      # @option widget = "switch"; label = "Disable registration"; group = "Access";
      ojuny.@optionPath@.disable_registration = true;

      # @option widget = "text"; label = "Database name"; group = "Database";
      ojuny.@optionPath@.database_name = "plausible";

      # @option widget = "text"; label = "Mail sender"; group = "Mail";
      ojuny.@optionPath@.mail_email = "plausible@localhost";

      # @option widget = "text"; label = "SMTP host"; group = "Mail";
      ojuny.@optionPath@.smtp_host = "localhost";

      # @option widget = "spin"; label = "SMTP port"; group = "Mail"; min = 1; max = 65535;
      ojuny.@optionPath@.smtp_port = 25;
    };
  };
}
