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
      # @option widget = "switch"; label = "Enable @name@"; group = "CommaFeed"; description = "Run the CommaFeed RSS reader.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "CommaFeed"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "commafeed";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "CommaFeed"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8082;

      # @option widget = "text"; label = "State directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/commafeed";

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file for CommaFeed secrets such as the admin password.";
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
