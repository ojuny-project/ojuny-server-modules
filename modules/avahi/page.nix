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
      # @option widget = "switch"; label = "Enable @name@"; group = "Avahi"; description = "Run Avahi for local mDNS service discovery.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Advertised host name"; group = "Avahi"; nullable = true;
      ojuny.@optionPath@.host_name = null;

      # @option widget = "text"; label = "mDNS domain"; group = "Avahi"; advanced = true;
      ojuny.@optionPath@.domain_name = "local";

      # @option widget = "switch"; label = "Open firewall"; group = "Avahi"; advanced = true;
      ojuny.@optionPath@.open_firewall = true;

      # @option widget = "switch"; label = "IPv4 NSS mDNS"; group = "Avahi";
      ojuny.@optionPath@.nssmdns4 = true;

      # @option widget = "switch"; label = "IPv6 NSS mDNS"; group = "Avahi"; advanced = true;
      ojuny.@optionPath@.nssmdns6 = false;

      # @option widget = "switch"; label = "Reflector"; group = "Avahi"; advanced = true;
      ojuny.@optionPath@.reflector = false;

      # @option widget = "switch"; label = "Publish workstation"; group = "Avahi"; advanced = true;
      ojuny.@optionPath@.publish_workstation = false;
    };
  };
}
