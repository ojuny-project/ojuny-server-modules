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
      # @option widget = "switch"; label = "Enable @name@"; group = "Woodpecker"; description = "Run the Woodpecker CI server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Woodpecker"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8000;

      # @option widget = "spin"; label = "gRPC port"; group = "Woodpecker"; min = 1; max = 65535; description = "Agent gRPC listener port.";
      ojuny.@optionPath@.grpc_port = 9000;

      # @option widget = "text"; label = "Subdomain"; group = "Woodpecker"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "woodpecker";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Woodpecker"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Open registration"; group = "Woodpecker"; description = "Allow any user from the configured forge to sign in.";
      ojuny.@optionPath@.open = false;

      # @option widget = "list"; label = "Administrators"; itemLabel = "Forge login"; addLabel = "Add administrator"; group = "Woodpecker"; description = "Forge user logins granted Woodpecker administrator access.";
      ojuny.@optionPath@.admins = [ ];

      # @option widget = "text"; label = "Forge environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Environment file containing forge OAuth and additional server settings.";
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
