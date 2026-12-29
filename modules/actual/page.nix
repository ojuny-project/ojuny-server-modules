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
      # @option widget = "switch"; label = "Enable @name@"; group = "Actual Budget"; description = "Run Actual Budget, a lightweight self-hosted budgeting app.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Actual Budget"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 5006;

      # @option widget = "text"; label = "Subdomain"; group = "Actual Budget"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "actual";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Actual Budget"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Actual Budget"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/actual";
    };
  };
}
