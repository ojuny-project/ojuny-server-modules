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
      # @option widget = "switch"; label = "Enable @name@"; group = "Dufs"; description = "Run the dufs lightweight web file server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Dufs"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "dufs";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Dufs"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 5000;

      # @option widget = "dropdown"; label = "Exposure"; group = "Dufs"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Serve path"; group = "Paths"; description = "Directory served by dufs. The default directory is created automatically; any other path must already exist.";
      ojuny.@optionPath@.serve_path = "/var/lib/dufs";

      # @option widget = "switch"; label = "Allow uploads"; group = "Access";
      ojuny.@optionPath@.allow_upload = true;

      # @option widget = "switch"; label = "Allow deletion"; group = "Access";
      ojuny.@optionPath@.allow_delete = true;

      # @option widget = "switch"; label = "Allow search"; group = "Access";
      ojuny.@optionPath@.allow_search = true;

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true; description = "Optional environment file containing DUFS_AUTH for access control.";
      ojuny.@optionPath@.environment_file = null;
    };
  };
}
