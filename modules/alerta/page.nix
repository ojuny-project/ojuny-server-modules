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
      # @option widget = "switch"; label = "Enable @name@"; group = "Alerta"; description = "Run Alerta with PostgreSQL-backed alert history.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Alerta"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 5000;

      # @option widget = "text"; label = "Subdomain"; group = "Alerta"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "alerta";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Alerta"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Log directory"; group = "Alerta"; advanced = true;
      ojuny.@optionPath@.log_dir = "/var/log/alerta";

      # @option widget = "list"; label = "CORS origins"; itemLabel = "Origin"; addLabel = "Add origin"; group = "Alerta"; advanced = true;
      ojuny.@optionPath@.cors_origins = [ ];

      # @option widget = "switch"; label = "Require authentication"; group = "Access";
      ojuny.@optionPath@.authentication_required = true;

      # @option widget = "switch"; label = "Allow sign-up"; group = "Access"; advanced = true;
      ojuny.@optionPath@.signup_enabled = true;

      # @option widget = "text"; label = "Database URL"; group = "Alerta"; advanced = true;
      ojuny.@optionPath@.database_url = "postgresql://alerta@/alerta?host=/run/postgresql";

      # @option widget = "text"; label = "Extra configuration"; group = "Alerta"; advanced = true; multiline = true;
      ojuny.@optionPath@.extra_config = "";
    };
  };
}
