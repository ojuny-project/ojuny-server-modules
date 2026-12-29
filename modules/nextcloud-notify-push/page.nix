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
      # @option widget = "switch"; label = "Enable @name@"; group = "Nextcloud"; description = "Run the Nextcloud notify_push backend behind Nextcloud /push/.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "dropdown"; label = "Log level"; group = "Nextcloud"; choices = [ "error" "warn" "info" "debug" "trace" ]; advanced = true;
      ojuny.@optionPath@.log_level = "info";

      # @option widget = "switch"; label = "Bend domain to localhost"; group = "Nextcloud"; advanced = true; description = "Resolve the Nextcloud host name to localhost for the notify_push backend.";
      ojuny.@optionPath@.bend_domain_to_localhost = false;

      # @option widget = "text"; label = "Nextcloud URL override"; group = "Nextcloud"; advanced = true; description = "Optional Nextcloud URL override. Leave empty to derive it from the nextcloud module.";
      ojuny.@optionPath@.nextcloud_url = "";
    };
  };
}
