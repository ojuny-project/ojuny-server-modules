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
      # @option widget = "switch"; label = "Enable @name@"; group = "Attic"; description = "Run the Attic Nix binary cache server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Attic"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8086;

      # @option widget = "text"; label = "Subdomain"; group = "Attic"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "attic";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Attic"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Environment file"; group = "Attic"; advanced = true;
      ojuny.@optionPath@.environment_file = "/var/lib/ojuny/attic/attic.env";

      # @option widget = "switch"; label = "Generate token secret"; group = "Attic"; advanced = true;
      ojuny.@optionPath@.generate_secret = true;

      # @option widget = "list"; label = "Allowed hosts"; itemLabel = "Host"; addLabel = "Add host"; group = "Attic"; advanced = true;
      ojuny.@optionPath@.allowed_hosts = [ ];

      # @option widget = "text"; label = "Database URL"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.database_url = "sqlite:///var/lib/atticd/server.db?mode=rwc";

      # @option widget = "dropdown"; label = "Storage type"; group = "Storage"; choices = [ "local" "s3" ];
      ojuny.@optionPath@.storage_type = "local";

      # @option widget = "text"; label = "Local storage path"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.storage_path = "/var/lib/atticd/storage";

      # @option widget = "text"; label = "S3 bucket"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.s3_bucket = "";

      # @option widget = "text"; label = "S3 region"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.s3_region = "us-east-1";

      # @option widget = "text"; label = "S3 endpoint"; group = "Storage"; advanced = true; nullable = true;
      ojuny.@optionPath@.s3_endpoint = null;

      # @option widget = "dropdown"; label = "Compression"; group = "Storage"; choices = [ "zstd" "brotli" "xz" "none" ]; advanced = true;
      ojuny.@optionPath@.compression_type = "zstd";
    };
  };
}
