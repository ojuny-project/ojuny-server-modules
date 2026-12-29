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
      # @option widget = "switch"; label = "Enable @name@"; group = "Backrest"; description = "Run Backrest, the restic backup web UI and scheduler.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Backrest"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 9898;

      # @option widget = "text"; label = "Subdomain"; group = "Backrest"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "backrest";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Backrest"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Backrest"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/backrest";

      # @option widget = "text"; label = "Cache directory"; group = "Backrest"; advanced = true;
      ojuny.@optionPath@.cache_dir = "/var/cache/backrest";

      # @option widget = "text"; label = "Config file"; group = "Backrest"; advanced = true; nullable = true;
      ojuny.@optionPath@.config_file = null;
    };
  };
}
