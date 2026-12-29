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
      # @option widget = "switch"; label = "Enable @name@"; group = "Teedy"; description = "Run Teedy document management in an OCI container with PostgreSQL.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Teedy"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8087;

      # @option widget = "text"; label = "Subdomain"; group = "Teedy"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "teedy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Teedy"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/teedy";

      # @option widget = "text"; label = "Image"; group = "Teedy"; advanced = true;
      ojuny.@optionPath@.image = "sismics/docs:v1.12";

      # @option widget = "text"; label = "Database host"; group = "Database"; advanced = true; description = "PostgreSQL host as seen from the container.";
      ojuny.@optionPath@.database_host = "host.docker.internal";

      # @option widget = "spin"; label = "Database port"; group = "Database"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.database_port = 5432;

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "teedy";

      # @option widget = "text"; label = "Admin email"; group = "Teedy";
      ojuny.@optionPath@.admin_email = "admin@example.com";

      # @option widget = "text"; label = "Admin password hash"; group = "Teedy"; advanced = true; description = "Bcrypt hash for the initial administrator password. Leave empty to skip initial admin creation.";
      ojuny.@optionPath@.admin_password_hash = "";

      # @option widget = "text"; label = "Database password file"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.database_password_file = "/var/lib/ojuny/teedy/database.env";

      # @option widget = "switch"; label = "Generate database password"; group = "Secrets"; description = "Generate the database password when the environment file is missing.";
      ojuny.@optionPath@.generate_database_password = true;
    };
  };
}
