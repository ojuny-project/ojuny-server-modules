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
      # @option widget = "switch"; label = "Enable @name@"; group = "Talk signaling"; description = "Run the standalone signaling backend for Nextcloud Talk.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Talk signaling"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8088;

      # @option widget = "text"; label = "Subdomain"; group = "Talk signaling"; description = "Subdomain label for the signaling server.";
      ojuny.@optionPath@.host_name = "talk";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Talk signaling"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory"; group = "Talk signaling"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/nextcloud-spreed-signaling";

      # @option widget = "list"; label = "TURN servers"; itemLabel = "TURN URL"; addLabel = "Add TURN server"; group = "TURN";
      ojuny.@optionPath@.turn_servers = [ ];

      # @option widget = "text"; label = "TURN API key file"; group = "TURN"; advanced = true; nullable = true;
      ojuny.@optionPath@.turn_apikey_file = null;

      # @option widget = "text"; label = "TURN secret file"; group = "TURN"; advanced = true; nullable = true;
      ojuny.@optionPath@.turn_secret_file = null;
    };
  };
}
