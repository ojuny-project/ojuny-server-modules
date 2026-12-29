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
      # @option widget = "switch"; label = "Enable @name@"; group = "Seafile"; description = "Run Seafile file sync and share in an OCI container.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Seafile"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8000;

      # @option widget = "text"; label = "Subdomain"; group = "Seafile"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "seafile";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Seafile"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/seafile";

      # @option widget = "text"; label = "Image"; group = "Seafile"; advanced = true;
      ojuny.@optionPath@.image = "seafileltd/seafile-mc:11.0-latest";

      # @option widget = "spin"; label = "Container web port"; group = "Seafile"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.container_port = 80;

      # @option widget = "text"; label = "Database host"; group = "Database"; advanced = true; description = "MariaDB host as seen from the container.";
      ojuny.@optionPath@.database_host = "host.docker.internal";

      # @option widget = "spin"; label = "Database port"; group = "Database"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.database_port = 3306;

      # @option widget = "spin"; label = "Memcached port"; group = "Cache"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.memcached_port = 11211;

      # @option widget = "text"; label = "Admin email"; group = "Seafile";
      ojuny.@optionPath@.admin_email = "admin@example.com";

      # @option widget = "text"; label = "Secret environment file"; group = "Secrets"; advanced = true; description = "File containing database, JWT and admin password values.";
      ojuny.@optionPath@.secret_file = "/var/lib/ojuny/seafile/seafile.env";

      # @option widget = "switch"; label = "Generate secrets"; group = "Secrets"; description = "Generate missing secret values in the environment file.";
      ojuny.@optionPath@.generate_secrets = true;
    };
  };
}
