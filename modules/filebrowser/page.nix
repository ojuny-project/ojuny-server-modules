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
      # @option widget = "switch"; label = "Enable FileBrowser"; group = "FileBrowser"; description = "Run the browser-based file manager.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "FileBrowser"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8090;

      # @option widget = "text"; label = "Subdomain"; group = "FileBrowser"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "filebrowser";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "FileBrowser"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Root directory"; group = "Storage"; description = "Directory managed by FileBrowser.";
      ojuny.@optionPath@.root_dir = "/var/lib/ojuny/filebrowser/files";

      # @option widget = "text"; label = "Database file"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.database_file = "/var/lib/ojuny/filebrowser/database.db";
    };
  };
}
