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
      # @option widget = "switch"; label = "Enable FlareSolverr"; group = "FlareSolverr"; description = "Run the Cloudflare challenge solver proxy.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "FlareSolverr"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8191;

      # @option widget = "text"; label = "Subdomain"; group = "FlareSolverr"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "flaresolverr";

      # @option widget = "dropdown"; label = "Exposure"; group = "FlareSolverr"; choices = [ "local" "proxy" ];
      ojuny.@optionPath@.expose = "local";
    };
  };
}
