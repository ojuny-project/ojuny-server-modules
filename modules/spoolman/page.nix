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
      # @option widget = "switch"; label = "Enable @name@"; group = "Spoolman"; description = "Run the Spoolman filament spool inventory tracker.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Spoolman"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7912;

      # @option widget = "text"; label = "Subdomain"; group = "Spoolman"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "spoolman";

      # @option widget = "text"; label = "CORS origin"; group = "Access"; advanced = true; nullable = true;
      ojuny.@optionPath@.cors_origin = null;

      # @option widget = "switch"; label = "Prometheus metrics"; group = "Monitoring"; advanced = true;
      ojuny.@optionPath@.metrics_enabled = true;
    };
  };
}
