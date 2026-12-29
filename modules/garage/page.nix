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
      # @option widget = "switch"; label = "Enable Garage"; group = "Garage"; description = "Run the S3-compatible object store.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "S3 API port"; group = "Garage"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3900;

      # @option widget = "text"; label = "Subdomain"; group = "Garage"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "garage";

      # @option widget = "dropdown"; label = "Exposure"; group = "Garage"; choices = [ "local" "proxy" "direct" ];
      ojuny.@optionPath@.expose = "local";

      # @option widget = "text"; label = "S3 region"; group = "Garage"; advanced = true;
      ojuny.@optionPath@.s3_region = "garage";

      # @option widget = "spin"; label = "RPC port"; group = "Garage"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.rpc_port = 3901;

      # @option widget = "spin"; label = "Admin API port"; group = "Garage"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.admin_port = 3903;

      # @option widget = "spin"; label = "Replication factor"; group = "Garage"; min = 1; max = 3; advanced = true;
      ojuny.@optionPath@.replication_factor = 1;

      # @option widget = "text"; label = "Environment file"; group = "Secrets"; advanced = true; description = "Contains generated Garage RPC and admin secrets.";
      ojuny.@optionPath@.env_file = "/var/lib/ojuny/garage/garage.env";
    };
  };
}
