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
      # @option widget = "switch"; label = "Enable PrivateBin"; group = "PrivateBin";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "PrivateBin";
      ojuny.@optionPath@.host_name = "pastebin";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "PrivateBin"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8087;

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/privatebin";

      # @option widget = "dropdown"; label = "Storage"; group = "Storage"; choices = [ "filesystem" "redis" ];
      ojuny.@optionPath@.storage = "filesystem";

      # @option widget = "switch"; label = "Discussions"; group = "PrivateBin";
      ojuny.@optionPath@.discussion = true;

      # @option widget = "dropdown"; label = "Default format"; group = "PrivateBin"; choices = [ "plaintext" "markdown" ];
      ojuny.@optionPath@.default_format = "plaintext";
    };
  };
}
