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
      # @option widget = "switch"; label = "Enable @name@"; group = "Coturn"; description = "Run the coturn TURN and STUN relay.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "DNS label"; group = "Coturn"; description = "DNS label used for the TURN relay service record.";
      ojuny.@optionPath@.host_name = "coturn";

      # @option widget = "spin"; label = "Listening port"; group = "Ports"; min = 1; max = 65535; description = "TURN and STUN listener port for UDP and TCP.";
      ojuny.@optionPath@.listening_port = 3478;

      # @option widget = "spin"; label = "TLS port"; group = "Ports"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.tls_port = 5349;

      # @option widget = "spin"; label = "Minimum relay port"; group = "Ports"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.min_port = 49152;

      # @option widget = "spin"; label = "Maximum relay port"; group = "Ports"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.max_port = 65535;

      # @option widget = "list"; label = "Listening IPs"; itemLabel = "IP address"; addLabel = "Add address"; group = "Network"; advanced = true; description = "Listener IP addresses. Empty uses all system addresses.";
      ojuny.@optionPath@.listening_ips = [ ];

      # @option widget = "list"; label = "Relay IPs"; itemLabel = "IP address"; addLabel = "Add address"; group = "Network"; advanced = true; description = "Relay IP addresses. Empty lets coturn choose the local address.";
      ojuny.@optionPath@.relay_ips = [ ];

      # @option widget = "text"; label = "External IP"; group = "Network"; advanced = true; nullable = true; description = "Optional external IP address advertised behind NAT.";
      ojuny.@optionPath@.external_ip = null;

      # @option widget = "text"; label = "Auth secret file"; group = "Secrets"; advanced = true; description = "File containing the shared TURN REST authentication secret.";
      ojuny.@optionPath@.auth_secret_file = "/var/lib/ojuny/coturn/turn-secret";

      # @option widget = "switch"; label = "Generate secret"; group = "Secrets"; description = "Generate the TURN REST authentication secret when the file is missing or empty.";
      ojuny.@optionPath@.generate_secret = true;

      # @option widget = "text"; label = "TLS certificate file"; group = "TLS"; advanced = true; nullable = true;
      ojuny.@optionPath@.cert_file = null;

      # @option widget = "text"; label = "TLS key file"; group = "TLS"; advanced = true; nullable = true;
      ojuny.@optionPath@.pkey_file = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Coturn"; choices = [ "direct" "local" ]; description = "Open the TURN ports on the server interface directly or keep them local only.";
      ojuny.@optionPath@.expose = "direct";
    };
  };
}
