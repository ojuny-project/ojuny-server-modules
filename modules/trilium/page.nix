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
      # @option widget = "switch"; label = "Enable @name@"; group = "Trilium"; description = "Run the Trilium hierarchical notes server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Trilium"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8088;

      # @option widget = "text"; label = "Subdomain"; group = "Trilium"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "trilium";

      # @option widget = "text"; label = "Data directory"; group = "Storage";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/trilium";

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; nullable = true;
      ojuny.@optionPath@.environment_file = null;

      # @option widget = "text"; label = "Instance name"; group = "Trilium"; advanced = true;
      ojuny.@optionPath@.instance_name = "Trilium";

      # @option widget = "switch"; label = "Disable authentication"; group = "Access"; description = "Allow unauthenticated access to the web interface. Keep disabled behind the reverse proxy.";
      ojuny.@optionPath@.no_authentication = false;
    };
  };
}
