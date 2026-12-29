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
      # @option widget = "switch"; label = "Enable Ghostfolio"; group = "Ghostfolio"; description = "Run the investment portfolio tracker.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Ghostfolio"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3333;

      # @option widget = "text"; label = "Subdomain"; group = "Ghostfolio"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "ghostfolio";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Ghostfolio"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Local PostgreSQL"; group = "Database"; description = "Provision a local PostgreSQL database. Disable to use a shared server.";
      ojuny.@optionPath@.database_create_locally = true;

      # @option widget = "switch"; label = "Local Redis"; group = "Database"; description = "Run a dedicated local Redis server. Disable to use a shared server.";
      ojuny.@optionPath@.redis_create_locally = true;

      # @option widget = "text"; label = "Redis host"; group = "Database"; advanced = true;
      ojuny.@optionPath@.redis_host = "127.0.0.1";

      # @option widget = "spin"; label = "Redis port"; group = "Database"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.redis_port = 6379;

      # @option widget = "text"; label = "Secrets file"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.env_file = "/var/lib/ojuny/ghostfolio/ghostfolio.env";
    };
  };
}
