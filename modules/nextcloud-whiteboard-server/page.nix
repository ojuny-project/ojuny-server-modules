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
      # @option widget = "switch"; label = "Enable @name@"; group = "Whiteboard"; description = "Run the Nextcloud Whiteboard websocket backend.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Backend port"; group = "Whiteboard"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 3004;

      # @option widget = "text"; label = "JWT secret file"; group = "Whiteboard"; advanced = true; description = "Environment file containing JWT_SECRET_KEY shared with the Whiteboard app.";
      ojuny.@optionPath@.secret_file = "/var/lib/ojuny/nextcloud-whiteboard-server/jwt.env";
    };
  };
}
