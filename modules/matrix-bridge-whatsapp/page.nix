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
      # @option widget = "switch"; label = "Enable @name@"; group = "Matrix bridges"; description = "Run the Matrix WhatsApp appservice bridge.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Homeserver URL"; group = "Matrix"; description = "URL the bridge uses to reach the Matrix homeserver.";
      ojuny.@optionPath@.homeserver_address = "http://127.0.0.1:8008";

      # @option widget = "text"; label = "Homeserver domain"; group = "Matrix"; description = "Matrix server name used for user IDs and permissions.";
      ojuny.@optionPath@.homeserver_domain = "matrix.lan";

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional file containing bridge secrets.";
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "switch"; label = "Register with Synapse"; group = "Matrix"; description = "Add the generated appservice registration to Synapse automatically.";
      ojuny.@optionPath@.register_to_synapse = true;
    };
  };
}
