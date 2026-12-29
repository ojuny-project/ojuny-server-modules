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
      # @option widget = "switch"; label = "Enable @name@"; group = "Matrix"; description = "Run the Synapse Matrix homeserver.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Matrix"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<domain>.";
      ojuny.@optionPath@.host_name = "matrix";

      # @option widget = "text"; label = "Matrix server name"; group = "Matrix"; description = "Public Matrix server name used in user IDs. Change this to the reachable domain.";
      ojuny.@optionPath@.server_name = "matrix.lan";

      # @option widget = "spin"; label = "HTTP port"; group = "Matrix"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8008;

      # @option widget = "dropdown"; label = "Exposure"; group = "Matrix"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "switch"; label = "Allow registration"; group = "Matrix"; description = "Allow users to register without an invitation.";
      ojuny.@optionPath@.allow_registration = false;

      # @option widget = "text"; label = "Maximum upload size"; group = "Matrix"; advanced = true;
      ojuny.@optionPath@.max_upload_size = "50M";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "matrix_synapse";

      # @option widget = "text"; label = "Database user"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_user = "matrix_synapse";

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/matrix-synapse";

      # @option widget = "switch"; label = "Redis"; group = "Redis"; description = "Use the shared Redis service for Synapse caching and worker replication.";
      ojuny.@optionPath@.redis_enable = false;

      # @option widget = "text"; label = "Redis host"; group = "Redis"; advanced = true;
      ojuny.@optionPath@.redis_host = "127.0.0.1";

      # @option widget = "spin"; label = "Redis port"; group = "Redis"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.redis_port = 6379;
    };
  };
}
