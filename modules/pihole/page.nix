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
      # @option widget = "switch"; label = "Enable @name@"; group = "Pi-hole";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Image"; group = "Pi-hole"; advanced = true;
      ojuny.@optionPath@.image = "pihole/pihole:latest";

      # @option widget = "spin"; label = "Internal DNS port"; group = "Pi-hole"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.dns_port = 5335;

      # @option widget = "spin"; label = "Web port"; group = "Pi-hole"; min = 1; max = 65535; description = "Pi-hole web UI port.";
      ojuny.@optionPath@.web_port = 8081;

      # @option widget = "text"; label = "Subdomain"; group = "Pi-hole"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "pihole";

      # @option widget = "dropdown"; label = "Exposure"; group = "Pi-hole"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Pi-hole"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/pihole";

      # @option widget = "text"; label = "Password env file"; group = "Pi-hole"; advanced = true; description = "File containing FTLCONF_webserver_api_password=... Generated when missing.";
      ojuny.@optionPath@.password_file = "/var/lib/ojuny/pihole/pihole.env";

      # @option widget = "switch"; label = "Generate password"; group = "Pi-hole"; description = "Generate a random web password when the file is missing.";
      ojuny.@optionPath@.generate_password = true;
    };
  };
}
