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
      # @option widget = "switch"; label = "Enable @name@"; group = "Hydra";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Hydra"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3000;

      # @option widget = "text"; label = "Subdomain"; group = "Hydra"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "hydra";

      # @option widget = "dropdown"; label = "Exposure"; group = "Hydra"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Admin password hash"; group = "Hydra"; advanced = true;
      ojuny.@optionPath@.admin_password_hash = "!";

      # @option widget = "spin"; label = "Max jobs"; group = "Queue"; min = 0; max = 1024; description = "Zero uses dynamic PSI scheduling.";
      ojuny.@optionPath@.max_jobs = 0;

      # @option widget = "spin"; label = "Max output size"; group = "Queue"; min = 0; unit = "bytes";
      ojuny.@optionPath@.max_output_size = 0;

      # @option widget = "spin"; label = "Minimum disk free"; group = "Queue"; min = 0; unit = "GiB";
      ojuny.@optionPath@.minimum_disk_free = 20;

      # @option widget = "spin"; label = "Minimum disk free, evaluator"; group = "Queue"; min = 0; unit = "GiB";
      ojuny.@optionPath@.minimum_disk_free_evaluator = 10;

      # @option widget = "switch"; label = "Use substitutes"; group = "Queue";
      ojuny.@optionPath@.use_substitutes = true;

      # @option widget = "table-list"; label = "Jobsets"; columns = [ "name" "flake" "checkinterval" "enabled" ]; columnTypes = [ "str" "str" "int" "bool" ]; addLabel = "Add jobset"; firstValueEditable = true; group = "Jobsets";
      ojuny.@optionPath@.jobsets = [
        {
          name = "ojuny-template";
          flake = "github:ojuny-project/ojuny-template";
          checkinterval = 300;
          enabled = true;
          schedulingshares = 100;
          keepnr = 3;
        }
      ];
    };
  };
}
