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
      # @option widget = "switch"; label = "Enable Plex"; group = "Plex"; description = "Run the unfree Plex Media Server package.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Plex";
      ojuny.@optionPath@.host_name = "plex";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Plex"; choices = [ "direct" "proxy" ];
      ojuny.@optionPath@.expose = "direct";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/plex";

      # @option widget = "switch"; label = "Open client ports"; group = "Plex"; description = "Open Plex direct client TCP and UDP ports in the firewall.";
      ojuny.@optionPath@.open_firewall = true;

      # @option widget = "text"; label = "Claim token environment file"; group = "Plex account"; advanced = true; nullable = true;
      ojuny.@optionPath@.claim_token_file = null;

      # @option widget = "list"; label = "Hardware acceleration devices"; itemLabel = "Device"; addLabel = "Add device"; group = "Transcoding";
      ojuny.@optionPath@.acceleration_devices = [ "*" ];
    };
  };
}
