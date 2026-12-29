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
      # @option widget = "switch"; label = "Enable @name@"; group = "Buildbot"; description = "Run the Buildbot continuous integration controller.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web port"; group = "Buildbot"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8010;

      # @option widget = "spin"; label = "Worker protocol port"; group = "Buildbot"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.pb_port = 9989;

      # @option widget = "text"; label = "Subdomain"; group = "Buildbot"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "buildbot";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Buildbot"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Repository"; group = "Builder";
      ojuny.@optionPath@.repository = "https://github.com/ojuny-project/ojuny-template.git";

      # @option widget = "text"; label = "Branch"; group = "Builder";
      ojuny.@optionPath@.branch = "main";

      # @option widget = "list"; label = "Build command"; itemLabel = "Argument"; addLabel = "Add argument"; group = "Builder";
      ojuny.@optionPath@.build_command = [ "nix" "flake" "check" ];

      # @option widget = "text"; label = "Builder name"; group = "Builder"; advanced = true;
      ojuny.@optionPath@.builder_name = "ojuny";

      # @option widget = "text"; label = "Worker name"; group = "Worker";
      ojuny.@optionPath@.worker_name = "ojuny-worker";

      # @option widget = "text"; label = "Worker password file"; group = "Worker"; advanced = true;
      ojuny.@optionPath@.worker_password_file = "/var/lib/ojuny/buildbot/worker-password";
    };
  };
}
