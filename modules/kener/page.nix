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
      # @option widget = "switch"; label = "Enable @name@"; group = "Kener"; description = "Run Kener as a status page and uptime monitor.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Kener"; min = 1; max = 65535; description = "Kener HTTP port.";
      ojuny.@optionPath@.port = 3003;

      # @option widget = "text"; label = "Subdomain"; group = "Kener"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "kener";

      # @option widget = "dropdown"; label = "Exposure"; group = "Kener"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Redis host"; group = "Redis"; advanced = true; description = "Shared Redis host.";
      ojuny.@optionPath@.redis_host = "127.0.0.1";

      # @option widget = "spin"; label = "Redis port"; group = "Redis"; min = 1; max = 65535; advanced = true; description = "Shared Redis port.";
      ojuny.@optionPath@.redis_port = 6379;

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; description = "Environment file containing KENER_SECRET_KEY.";
      ojuny.@optionPath@.environment_file = "/var/lib/ojuny/kener/kener.env";
    };
  };
}
