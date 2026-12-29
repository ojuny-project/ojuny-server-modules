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
      # @option widget = "switch"; label = "Enable FreshRSS"; group = "FreshRSS"; description = "Run the FreshRSS feed reader.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "FreshRSS"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8094;

      # @option widget = "text"; label = "Subdomain"; group = "FreshRSS"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "freshrss";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "FreshRSS"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/freshrss/data";

      # @option widget = "text"; label = "Admin password file"; group = "Secrets"; advanced = true; description = "Generated when missing.";
      ojuny.@optionPath@.password_file = "/var/lib/ojuny/freshrss/admin-password";

      # @option widget = "text"; label = "Default user"; group = "FreshRSS";
      ojuny.@optionPath@.default_user = "admin";

      # @option widget = "dropdown"; label = "Language"; group = "FreshRSS"; choices = [ "en" "de" "fr" "es" "nl" ];
      ojuny.@optionPath@.language = "en";

      # @option widget = "switch"; label = "API access"; group = "FreshRSS"; description = "Enable the Google Reader and Fever APIs.";
      ojuny.@optionPath@.api_enable = true;

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "freshrss";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "freshrss";
    };
  };
}
