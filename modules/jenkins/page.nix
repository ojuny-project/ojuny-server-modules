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
      # @option widget = "switch"; label = "Enable @name@"; group = "Jenkins"; description = "Run Jenkins as the local CI automation server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Jenkins"; min = 1; max = 65535; description = "Jenkins HTTP port.";
      ojuny.@optionPath@.port = 8087;

      # @option widget = "text"; label = "Subdomain"; group = "Jenkins"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "jenkins";

      # @option widget = "dropdown"; label = "Exposure"; group = "Jenkins"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Home directory"; group = "Storage"; advanced = true; description = "Jenkins home and job state directory.";
      ojuny.@optionPath@.home_dir = "/var/lib/ojuny/jenkins";

      # @option widget = "list"; label = "Java options"; itemLabel = "Option"; addLabel = "Add option"; group = "Runtime"; advanced = true; description = "Extra Java runtime options for the Jenkins process.";
      ojuny.@optionPath@.java_options = [ "-Xmx1g" ];
    };
  };
}
