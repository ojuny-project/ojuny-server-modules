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
      # @option widget = "switch"; label = "Enable @name@"; group = "Moonraker"; description = "Run the Moonraker API server for Klipper.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Moonraker"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "moonraker";

      # @option widget = "spin"; label = "API port"; group = "Moonraker"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 7125;

      # @option widget = "dropdown"; label = "Exposure"; group = "Moonraker"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "switch"; label = "Allow system control"; group = "Moonraker"; description = "Allow Moonraker to manage systemd services, reboot and shut down the host.";
      ojuny.@optionPath@.allow_system_control = false;

      # @option widget = "text"; label = "State directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/moonraker";

      # @option widget = "list"; label = "Trusted clients"; itemLabel = "CIDR"; addLabel = "Add CIDR"; group = "Moonraker"; description = "Client addresses or CIDR ranges allowed to access the API without login.";
      ojuny.@optionPath@.trusted_clients = [
        "127.0.0.1"
        "::1"
        "10.0.0.0/8"
        "172.16.0.0/12"
        "192.168.0.0/16"
      ];
    };
  };
}
