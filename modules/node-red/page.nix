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
      # @option widget = "switch"; label = "Enable @name@"; group = "Node-RED"; description = "Run Node-RED visual flow automation.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Node-RED"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 1880;

      # @option widget = "text"; label = "Subdomain"; group = "Node-RED"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "node-red";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Node-RED"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/node-red";

      # @option widget = "switch"; label = "Safe mode"; group = "Node-RED"; advanced = true;
      ojuny.@optionPath@.safe = false;

      # @option widget = "switch"; label = "Runtime npm and gcc"; group = "Node-RED"; advanced = true; description = "Allow installing palette nodes at runtime.";
      ojuny.@optionPath@.with_npm_and_gcc = false;
    };
  };
}
