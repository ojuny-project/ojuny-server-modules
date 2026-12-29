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
      # @option widget = "switch"; label = "Enable @name@"; group = "Matrix"; description = "Run the lightweight Tuwunel Matrix homeserver.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Matrix"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "matrix";

      # @option widget = "text"; label = "Matrix server name"; group = "Matrix"; description = "Public Matrix server name used in user IDs. Change this to the reachable domain.";
      ojuny.@optionPath@.server_name = "matrix.lan";

      # @option widget = "spin"; label = "HTTP port"; group = "Matrix"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 6167;

      # @option widget = "dropdown"; label = "Exposure"; group = "Matrix"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "switch"; label = "Allow registration"; group = "Matrix"; description = "Allow new Matrix accounts to register.";
      ojuny.@optionPath@.allow_registration = false;

      # @option widget = "switch"; label = "Allow federation"; group = "Matrix"; description = "Federate with other Matrix homeservers.";
      ojuny.@optionPath@.allow_federation = true;

      # @option widget = "spin"; label = "Maximum request size"; group = "Matrix"; advanced = true; description = "Maximum request size in bytes.";
      ojuny.@optionPath@.max_request_size = 20000000;

      # @option widget = "text"; label = "State directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.state_directory = "tuwunel";

      # @option widget = "list"; label = "Trusted servers"; itemLabel = "Server"; addLabel = "Add server"; group = "Matrix"; advanced = true;
      ojuny.@optionPath@.trusted_servers = [
        "matrix.org"
      ];
    };
  };
}
