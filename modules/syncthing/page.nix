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
      # @option widget = "switch"; label = "Enable @name@"; group = "Syncthing"; description = "Run the Syncthing continuous file synchronization daemon.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web UI port"; group = "Syncthing"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8384;

      # @option widget = "text"; label = "Subdomain"; group = "Syncthing"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "syncthing";

      # @option widget = "dropdown"; label = "Exposure"; group = "Syncthing"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/syncthing";

      # @option widget = "text"; label = "Web UI password file"; group = "Access"; advanced = true; nullable = true;
      ojuny.@optionPath@.gui_password_file = null;

      # @option widget = "switch"; label = "Open sync ports"; group = "Network"; description = "Open TCP 22000 and UDP 21027/22000 in the firewall.";
      ojuny.@optionPath@.open_ports = true;
    };
  };
}
