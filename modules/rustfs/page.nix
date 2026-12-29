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
      # @option widget = "switch"; label = "Enable RustFS"; group = "RustFS";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Console subdomain"; group = "RustFS";
      ojuny.@optionPath@.host_name = "s3";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "S3 API port"; group = "RustFS"; min = 1; max = 65535;
      ojuny.@optionPath@.api_port = 9000;

      # @option widget = "spin"; label = "Console port"; group = "RustFS"; min = 1; max = 65535;
      ojuny.@optionPath@.console_port = 9001;

      # @option widget = "text"; label = "Listen address"; group = "RustFS"; advanced = true;
      ojuny.@optionPath@.listen_address = "127.0.0.1";

      # @option widget = "text"; label = "Data directory"; group = "Storage";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/rustfs";

      # @option widget = "text"; label = "Region"; group = "RustFS";
      ojuny.@optionPath@.region = "us-east-1";

      # @option widget = "switch"; label = "Enable console"; group = "RustFS";
      ojuny.@optionPath@.console_enable = true;

      # @option widget = "dropdown"; label = "Console exposure"; group = "RustFS"; choices = [ "local" "proxy" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Credentials environment file"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.environment_file = "/var/lib/ojuny/rustfs/credentials.env";

      # @option widget = "switch"; label = "Generate credentials"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.generate_credentials = true;
    };
  };
}
