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
      # @option widget = "switch"; label = "Enable @name@"; group = "Outline"; description = "Run Outline as a team wiki and knowledge base.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Outline"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3005;

      # @option widget = "text"; label = "Subdomain"; group = "Outline"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "outline";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "text"; label = "Public URL"; group = "Outline"; advanced = true; description = "Optional public URL. Leave empty to derive it from the subdomain or public FQDN.";
      ojuny.@optionPath@.public_url = "";

      # @option widget = "dropdown"; label = "Exposure"; group = "Outline"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "PostgreSQL URL"; group = "Database"; advanced = true; description = "PostgreSQL URL, or local to use the local PostgreSQL instance.";
      ojuny.@optionPath@.database_url = "local";

      # @option widget = "text"; label = "Redis URL"; group = "Database"; advanced = true; description = "Redis URL, or local to use a local Outline Redis server.";
      ojuny.@optionPath@.redis_url = "local";

      # @option widget = "text"; label = "Local upload directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/outline/data";

      # @option widget = "dropdown"; label = "Storage type"; group = "Storage"; choices = [ "local" "s3" ];
      ojuny.@optionPath@.storage_type = "local";

      # @option widget = "text"; label = "S3 bucket"; group = "S3 storage"; advanced = true;
      ojuny.@optionPath@.s3_bucket = "outline";

      # @option widget = "text"; label = "S3 endpoint"; group = "S3 storage"; advanced = true; description = "S3-compatible endpoint URL.";
      ojuny.@optionPath@.s3_endpoint = "";

      # @option widget = "text"; label = "S3 region"; group = "S3 storage"; advanced = true;
      ojuny.@optionPath@.s3_region = "us-east-1";

      # @option widget = "text"; label = "S3 access key"; group = "S3 storage"; advanced = true;
      ojuny.@optionPath@.s3_access_key = "";

      # @option widget = "text"; label = "S3 secret key file"; group = "S3 storage"; advanced = true;
      ojuny.@optionPath@.s3_secret_key_file = "";

      # @option widget = "switch"; label = "Force HTTPS"; group = "Outline"; advanced = true;
      ojuny.@optionPath@.force_https = false;

      # @option widget = "text"; label = "OIDC client ID"; group = "OIDC"; advanced = true;
      ojuny.@optionPath@.oidc_client_id = "";

      # @option widget = "text"; label = "OIDC client secret file"; group = "OIDC"; advanced = true;
      ojuny.@optionPath@.oidc_client_secret_file = "";

      # @option widget = "text"; label = "OIDC authorization URL"; group = "OIDC"; advanced = true;
      ojuny.@optionPath@.oidc_auth_url = "";

      # @option widget = "text"; label = "OIDC token URL"; group = "OIDC"; advanced = true;
      ojuny.@optionPath@.oidc_token_url = "";

      # @option widget = "text"; label = "OIDC userinfo URL"; group = "OIDC"; advanced = true;
      ojuny.@optionPath@.oidc_userinfo_url = "";
    };
  };
}
