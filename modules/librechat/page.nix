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
      # @option widget = "switch"; label = "Enable @name@"; group = "LibreChat"; description = "Run LibreChat as the multi-provider AI chat interface.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "LibreChat"; min = 1; max = 65535; description = "LibreChat HTTP port.";
      ojuny.@optionPath@.port = 3080;

      # @option widget = "text"; label = "Subdomain"; group = "LibreChat"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "librechat";

      # @option widget = "dropdown"; label = "Exposure"; group = "LibreChat"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true; description = "LibreChat data, uploads, logs, and secret directory.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/librechat";

      # @option widget = "text"; label = "MongoDB URI"; group = "Database"; advanced = true; description = "MongoDB connection URI for LibreChat.";
      ojuny.@optionPath@.mongo_uri = "mongodb://127.0.0.1:27017/librechat";

      # @option widget = "switch"; label = "Allow registration"; group = "Access"; description = "Allow new users to register through the web interface.";
      ojuny.@optionPath@.allow_registration = false;
    };
  };
}
