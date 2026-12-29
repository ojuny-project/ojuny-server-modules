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
      # @option widget = "switch"; label = "Enable @name@"; group = "Transmission"; description = "Run the Transmission BitTorrent daemon.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web UI port"; group = "Transmission"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 9091;

      # @option widget = "text"; label = "Subdomain"; group = "Transmission"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "transmission";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Peer port"; group = "Network"; min = 1; max = 65535;
      ojuny.@optionPath@.peer_port = 51413;

      # @option widget = "switch"; label = "Open peer port"; group = "Network"; description = "Open the TCP and UDP peer port in the firewall.";
      ojuny.@optionPath@.open_peer_ports = true;

      # @option widget = "text"; label = "Home directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.home_dir = "/var/lib/ojuny/transmission";

      # @option widget = "text"; label = "Download directory"; group = "Storage";
      ojuny.@optionPath@.download_dir = "/var/lib/ojuny/media/downloads";
    };
  };
}
