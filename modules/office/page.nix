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
      # @option widget = "switch"; label = "Enable @name@"; group = "Office"; description = "Run Collabora Online for Nextcloud documents.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Collabora port"; group = "Office"; min = 1; max = 65535; advanced = true; description = "Internal Collabora port.";
      ojuny.@optionPath@.collabora_port = 9980;

      # @option widget = "text"; label = "Collabora subdomain"; group = "Office"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.collabora_host_name = "collabora";
    };
  };
}
