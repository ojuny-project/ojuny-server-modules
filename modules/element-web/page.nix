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
      # @option widget = "switch"; label = "Enable @name@"; group = "Element"; description = "Serve the Element web client behind the base reverse proxy.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Element"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "element";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Element"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8086;

      # @option widget = "text"; label = "Homeserver URL"; group = "Matrix"; advanced = true; description = "Matrix homeserver base URL embedded in Element config. Empty uses the enabled Matrix module or matrix.<server-hostname>.<domain>.";
      ojuny.@optionPath@.homeserver_url = "";

      # @option widget = "text"; label = "Matrix server name"; group = "Matrix"; advanced = true; description = "Matrix server name embedded in Element config. Empty uses the enabled Matrix module or the base domain.";
      ojuny.@optionPath@.server_name = "";

      # @option widget = "text"; label = "Brand"; group = "Element"; advanced = true;
      ojuny.@optionPath@.brand = "Element";
    };
  };
}
