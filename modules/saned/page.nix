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
      # @option widget = "switch"; label = "Enable saned"; group = "SANED";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Host label"; group = "SANED";
      ojuny.@optionPath@.host_name = "scanner";

      # @option widget = "list"; label = "Allowed networks"; itemLabel = "Network"; addLabel = "Add network"; group = "Access"; description = "Client networks or hosts permitted by saned.conf.";
      ojuny.@optionPath@.allowed_networks = [ ];

      # @option widget = "text"; label = "Extra saned configuration"; group = "Access";
      ojuny.@optionPath@.extra_config = "";

      # @option widget = "list"; label = "Probe hosts"; itemLabel = "Host"; addLabel = "Add host"; group = "Clients"; description = "Remote SANE hosts probed by local clients through net.conf.";
      ojuny.@optionPath@.probe_hosts = [ ];

      # @option widget = "switch"; label = "Open firewall"; group = "SANED"; description = "Open TCP port 6566 for saned.";
      ojuny.@optionPath@.open_firewall = true;
    };
  };
}
