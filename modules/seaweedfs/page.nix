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
      # @option widget = "switch"; label = "Enable @name@"; group = "SeaweedFS"; description = "Run SeaweedFS master, volume, filer and S3 services.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Filer subdomain"; group = "SeaweedFS"; description = "Subdomain label for the filer UI. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "seaweedfs";

      # @option widget = "dropdown"; label = "Exposure"; group = "SeaweedFS"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/seaweedfs";

      # @option widget = "spin"; label = "S3 port"; group = "Ports"; min = 1; max = 65535;
      ojuny.@optionPath@.s3_port = 8333;

      # @option widget = "spin"; label = "Filer port"; group = "Ports"; min = 1; max = 65535;
      ojuny.@optionPath@.filer_port = 8888;

      # @option widget = "spin"; label = "Master port"; group = "Ports"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.master_port = 9333;

      # @option widget = "spin"; label = "Volume port"; group = "Ports"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.volume_port = 8080;

      # @option widget = "text"; label = "Advertised IP"; group = "Network"; advanced = true;
      ojuny.@optionPath@.ip = "127.0.0.1";

      # @option widget = "text"; label = "S3 config file"; group = "S3"; advanced = true; nullable = true; description = "Optional SeaweedFS S3 identity and credential JSON file.";
      ojuny.@optionPath@.s3_config_file = null;
    };
  };
}
