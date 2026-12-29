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
      # @option widget = "switch"; label = "Enable Resilio Sync"; group = "Resilio Sync";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Resilio Sync";
      ojuny.@optionPath@.host_name = "resilio";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Web UI port"; group = "Resilio Sync"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 9000;

      # @option widget = "dropdown"; label = "Exposure"; group = "Resilio Sync"; choices = [ "direct" "proxy" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Storage path"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.storage_path = "/var/lib/ojuny/resilio-sync";

      # @option widget = "text"; label = "Sync root"; group = "Storage";
      ojuny.@optionPath@.directory_root = "/var/lib/ojuny/sync";

      # @option widget = "spin"; label = "Peer listening port"; group = "Sync"; min = 0; max = 65535; description = "Zero chooses a random port.";
      ojuny.@optionPath@.listening_port = 0;

      # @option widget = "text"; label = "Device name"; group = "Sync";
      ojuny.@optionPath@.device_name = "resilio";

      # @option widget = "switch"; label = "Enable web UI"; group = "Resilio Sync";
      ojuny.@optionPath@.enable_webui = true;

      # @option widget = "switch"; label = "Check for updates"; group = "Resilio Sync"; advanced = true;
      ojuny.@optionPath@.check_for_updates = false;

      # @option widget = "switch"; label = "Enable UPnP"; group = "Sync"; advanced = true;
      ojuny.@optionPath@.use_upnp = false;
    };
  };
}
