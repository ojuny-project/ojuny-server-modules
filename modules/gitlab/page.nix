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
      # @option widget = "switch"; label = "Enable GitLab"; group = "GitLab"; description = "Run the full GitLab server. This module is resource-intensive.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "GitLab"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8097;

      # @option widget = "text"; label = "Subdomain"; group = "GitLab"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gitlab";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "GitLab"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State path"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.state_path = "/var/lib/ojuny/gitlab/state";

      # @option widget = "text"; label = "Secrets directory"; group = "Secrets"; advanced = true;
      ojuny.@optionPath@.secret_dir = "/var/lib/ojuny/gitlab/secrets";

      # @option widget = "text"; label = "Database name"; group = "Database"; advanced = true;
      ojuny.@optionPath@.database_name = "gitlab";

      # @option widget = "text"; label = "Initial root email"; group = "GitLab";
      ojuny.@optionPath@.initial_root_email = "admin@example.invalid";

      # @option widget = "spin"; label = "Puma workers"; group = "Performance"; min = 1; max = 32; advanced = true;
      ojuny.@optionPath@.puma_workers = 2;

      # @option widget = "spin"; label = "Sidekiq concurrency"; group = "Performance"; min = 1; max = 64; advanced = true;
      ojuny.@optionPath@.sidekiq_concurrency = 1;
    };
  };
}
