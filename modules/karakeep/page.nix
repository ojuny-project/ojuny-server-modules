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
      # @option widget = "switch"; label = "Enable @name@"; group = "Karakeep"; description = "Run Karakeep for bookmark hoarding and web archiving.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Karakeep"; min = 1; max = 65535; description = "Karakeep web port.";
      ojuny.@optionPath@.port = 3001;

      # @option widget = "text"; label = "Subdomain"; group = "Karakeep"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "karakeep";

      # @option widget = "dropdown"; label = "Exposure"; group = "Karakeep"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "switch"; label = "Headless browser"; group = "Archiving"; description = "Run the headless browser for screenshots and page archiving.";
      ojuny.@optionPath@.browser = true;

      # @option widget = "spin"; label = "Browser port"; group = "Archiving"; min = 1; max = 65535; advanced = true; description = "Loopback port of the Karakeep headless browser.";
      ojuny.@optionPath@.browser_port = 9222;
    };
  };
}
