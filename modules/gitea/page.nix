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
      # @option widget = "switch"; label = "Enable Gitea"; group = "Gitea"; description = "Run Gitea Git hosting and collaboration server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Gitea"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3003;

      # @option widget = "text"; label = "Subdomain"; group = "Gitea"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "gitea";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Gitea"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "spin"; label = "SSH port"; group = "Gitea"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.ssh_port = 2223;

      # @option widget = "text"; label = "State directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/gitea";

      # @option widget = "switch"; label = "Open registration"; group = "Access"; description = "Allow new users to register themselves.";
      ojuny.@optionPath@.enable_registration = false;

      # @option widget = "switch"; label = "Actions"; group = "Features"; description = "Enable Gitea Actions.";
      ojuny.@optionPath@.actions_enable = true;

      # @option widget = "switch"; label = "Packages and registries"; group = "Features"; description = "Enable package and container registries.";
      ojuny.@optionPath@.packages_enable = true;
    };
  };
}
