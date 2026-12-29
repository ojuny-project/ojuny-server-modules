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
      # @option widget = "switch"; label = "Enable @name@"; group = "MicroBin"; description = "Run the MicroBin pastebin and file sharing service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "MicroBin"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "paste";

      # @option widget = "spin"; label = "HTTP port"; group = "MicroBin"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8080;

      # @option widget = "dropdown"; label = "Exposure"; group = "MicroBin"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "text"; label = "Password file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file containing MicroBin basic-auth, admin or uploader passwords.";
      ojuny.@optionPath@.password_file = null;
    };
  };
}
