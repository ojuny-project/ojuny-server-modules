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
      # @option widget = "switch"; label = "Enable Qdrant"; group = "Qdrant";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Qdrant";
      ojuny.@optionPath@.host_name = "qdrant";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "HTTP port"; group = "Qdrant"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 6333;

      # @option widget = "spin"; label = "gRPC port"; group = "Qdrant"; min = 1; max = 65535;
      ojuny.@optionPath@.grpc_port = 6334;

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/qdrant";

      # @option widget = "dropdown"; label = "Exposure"; group = "Qdrant"; choices = [ "local" "proxy" ];
      ojuny.@optionPath@.expose = "local";
    };
  };
}
