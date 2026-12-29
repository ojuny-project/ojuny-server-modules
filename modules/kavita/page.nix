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
      # @option widget = "switch"; label = "Enable @name@"; group = "Kavita"; description = "Run Kavita as a comics, manga, and ebook server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Kavita"; min = 1; max = 65535; description = "Kavita HTTP port.";
      ojuny.@optionPath@.port = 5000;

      # @option widget = "text"; label = "Subdomain"; group = "Kavita"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "kavita";

      # @option widget = "dropdown"; label = "Exposure"; group = "Kavita"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true; description = "Kavita state and library configuration directory.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/kavita";

      # @option widget = "text"; label = "Token key file"; group = "Secrets"; advanced = true; description = "File containing the Kavita token signing key.";
      ojuny.@optionPath@.token_key_file = "/var/lib/ojuny/kavita/token-key";
    };
  };
}
