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
      # @option widget = "switch"; label = "Enable @name@"; group = "ScanServJS"; description = "Run the ScanServJS web frontend for SANE scanners.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "ScanServJS"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8090;

      # @option widget = "text"; label = "Subdomain"; group = "ScanServJS"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "scanservjs";

      # @option widget = "dropdown"; label = "Exposure"; group = "ScanServJS"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/scanservjs";

      # @option widget = "text"; label = "SANE network host"; group = "Scanner"; advanced = true; nullable = true; description = "Optional saned host for the SANE network backend. Leave empty for local scanners.";
      ojuny.@optionPath@.scanner_host = null;
    };
  };
}
