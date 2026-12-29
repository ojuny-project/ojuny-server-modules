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
      # @option widget = "switch"; label = "Enable @name@"; group = "PairDrop"; description = "Run PairDrop for local WebRTC file transfer.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "PairDrop"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3010;

      # @option widget = "text"; label = "Subdomain"; group = "PairDrop"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "pairdrop";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "PairDrop"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "STUN URL"; group = "WebRTC"; nullable = true; description = "Optional STUN URL for ICE traversal.";
      ojuny.@optionPath@.stun_url = "";

      # @option widget = "text"; label = "TURN URL"; group = "WebRTC"; description = "Optional TURN URL from the coturn module for relayed transfers.";
      ojuny.@optionPath@.turn_url = "";

      # @option widget = "text"; label = "TURN username"; group = "WebRTC"; advanced = true;
      ojuny.@optionPath@.turn_username = "";

      # @option widget = "text"; label = "TURN credential"; group = "WebRTC"; advanced = true;
      ojuny.@optionPath@.turn_credential = "";
    };
  };
}
