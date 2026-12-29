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
      # @option widget = "switch"; label = "Enable @name@"; group = "Yopass"; description = "Run the Yopass one-time secret sharing service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Yopass"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 1337;

      # @option widget = "text"; label = "Subdomain"; group = "Yopass"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "yopass";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Yopass"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "spin"; label = "Redis port"; group = "Redis"; advanced = true; min = 1; max = 65535; description = "Port for the private Redis server when the shared redis page is not enabled.";
      ojuny.@optionPath@.redis_port = 6379;

      # @option widget = "text"; label = "Redis URL"; group = "Redis"; advanced = true; nullable = true; description = "Optional explicit Redis connection URL.";
      ojuny.@optionPath@.redis_url = null;

      # @option widget = "text"; label = "Maximum file size"; group = "Yopass"; advanced = true;
      ojuny.@optionPath@.max_file_size = "10MB";

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true;
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
