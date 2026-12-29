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
      # @option widget = "switch"; label = "Enable @name@"; group = "Matrix"; description = "Run the Dendrite Matrix homeserver.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Matrix"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "matrix";

      # @option widget = "text"; label = "Matrix server name"; group = "Matrix"; description = "Public Matrix server name used in user IDs. Change this to the reachable domain.";
      ojuny.@optionPath@.server_name = "matrix.lan";

      # @option widget = "spin"; label = "HTTP port"; group = "Matrix"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8008;

      # @option widget = "dropdown"; label = "Exposure"; group = "Matrix"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "switch"; label = "Allow registration"; group = "Matrix"; description = "Allow new Matrix accounts to register without an invitation.";
      ojuny.@optionPath@.allow_registration = false;
    };
  };
}
