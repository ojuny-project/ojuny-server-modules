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
      # @option widget = "switch"; label = "Enable SABnzbd"; group = "SABnzbd";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "SABnzbd";
      ojuny.@optionPath@.host_name = "sabnzbd";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Web UI port"; group = "SABnzbd"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8082;

      # @option widget = "dropdown"; label = "Exposure"; group = "SABnzbd"; choices = [ "direct" "proxy" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.state_dir = "sabnzbd";

      # @option widget = "switch"; label = "Allow web UI configuration writes"; group = "SABnzbd";
      ojuny.@optionPath@.allow_config_write = true;
    };
  };
}
