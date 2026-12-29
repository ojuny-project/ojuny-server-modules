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
      # @option widget = "switch"; label = "Enable @name@"; group = "Ente"; description = "Run the Ente encrypted photo storage stack.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Ente"; description = "Subdomain label for the Ente web app. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "ente";

      # @option widget = "text"; label = "API subdomain"; group = "Ente"; description = "Subdomain label for the Ente Museum API.";
      ojuny.@optionPath@.api_host_name = "ente-api";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "text"; label = "API public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.api_public_host = null;

      # @option widget = "spin"; label = "Web port"; group = "Ente"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3000;

      # @option widget = "text"; label = "API origin"; group = "Ente"; advanced = true; nullable = true; description = "Optional browser-facing API origin embedded in the web app. Empty derives it from the API host name.";
      ojuny.@optionPath@.api_origin = null;

      # @option widget = "text"; label = "State directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/ente";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "ente";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "ente";

      # @option widget = "text"; label = "Server image"; group = "Images"; advanced = true;
      ojuny.@optionPath@.image_server = "ghcr.io/ente/server:latest";

      # @option widget = "text"; label = "Web image"; group = "Images"; advanced = true;
      ojuny.@optionPath@.image_web = "ghcr.io/ente/web:latest";

      # @option widget = "text"; label = "S3 endpoint"; group = "S3"; advanced = true; nullable = true; description = "S3 endpoint URL for photo storage. Empty derives it from an enabled S3 provider or uses the Garage default.";
      ojuny.@optionPath@.s3_endpoint = null;

      # @option widget = "text"; label = "S3 region"; group = "S3"; advanced = true;
      ojuny.@optionPath@.s3_region = "eu-central-2";

      # @option widget = "text"; label = "S3 bucket"; group = "S3"; advanced = true;
      ojuny.@optionPath@.s3_bucket = "b2-eu-cen";

      # @option widget = "text"; label = "S3 access key file"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.s3_access_key_file = "/var/lib/ojuny/ente/s3-access-key";

      # @option widget = "text"; label = "S3 secret key file"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.s3_secret_key_file = "/var/lib/ojuny/ente/s3-secret-key";

      # @option widget = "switch"; label = "Allow local S3 buckets"; group = "S3"; advanced = true;
      ojuny.@optionPath@.s3_local_buckets = true;

      # @option widget = "switch"; label = "Path-style S3 URLs"; group = "S3"; advanced = true;
      ojuny.@optionPath@.s3_path_style_urls = true;
    };
  };
}
