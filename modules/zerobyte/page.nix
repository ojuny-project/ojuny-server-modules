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
      # @option widget = "switch"; label = "Enable @name@"; group = "Zerobyte"; description = "Run the Zerobyte Restic backup automation web UI.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Zerobyte"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 4096;

      # @option widget = "text"; label = "Subdomain"; group = "Zerobyte"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "zerobyte";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Zerobyte"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Zerobyte"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/zerobyte";

      # @option widget = "text"; label = "Application secret file"; group = "Access"; advanced = true;
      ojuny.@optionPath@.app_secret_file = "/var/lib/ojuny/zerobyte/app-secret";

      # @option widget = "switch"; label = "Generate secret"; group = "Access"; description = "Generate a random application secret when the file is empty.";
      ojuny.@optionPath@.generate_app_secret = true;

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true;
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "text"; label = "Provisioning file"; group = "Zerobyte"; advanced = true; nullable = true; description = "Optional JSON provisioning file for repositories and volumes.";
      ojuny.@optionPath@.provisioning_file = null;

      # @option widget = "dropdown"; label = "Log level"; group = "Zerobyte"; advanced = true; choices = [ "debug" "info" "warn" "error" ];
      ojuny.@optionPath@.log_level = "info";
    };
  };
}
