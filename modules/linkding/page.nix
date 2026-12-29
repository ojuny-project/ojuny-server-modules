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
      # @option widget = "switch"; label = "Enable @name@"; group = "Linkding"; description = "Run Linkding as a lightweight bookmark manager.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Linkding"; min = 1; max = 65535; description = "Linkding HTTP port.";
      ojuny.@optionPath@.port = 9090;

      # @option widget = "text"; label = "Subdomain"; group = "Linkding"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "linkding";

      # @option widget = "dropdown"; label = "Exposure"; group = "Linkding"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true; description = "Linkding data directory for the SQLite database, favicons, previews, and assets.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/linkding";

      # @option widget = "dropdown"; label = "Database"; group = "Database"; choices = [ "sqlite" "postgres" ]; advanced = true; description = "PostgreSQL uses the shared PostgreSQL socket.";
      ojuny.@optionPath@.database_type = "sqlite";
    };
  };
}
