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
      # @option widget = "switch"; label = "Enable @name@"; group = "BookStack"; description = "Run the BookStack wiki with MariaDB.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "BookStack"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8082;

      # @option widget = "text"; label = "Subdomain"; group = "BookStack"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "bookstack";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "BookStack"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "BookStack"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/bookstack";

      # @option widget = "text"; label = "Application key file"; group = "BookStack"; advanced = true;
      ojuny.@optionPath@.app_key_file = "/var/lib/ojuny/bookstack/app_key";

      # @option widget = "text"; label = "Site owner"; group = "BookStack";
      ojuny.@optionPath@.site_owner = "admin@localhost";

      # @option widget = "text"; label = "Maximum upload size"; group = "BookStack"; advanced = true;
      ojuny.@optionPath@.max_upload_size = "18M";
    };
  };
}
