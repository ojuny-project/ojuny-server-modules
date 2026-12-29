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
      # @option widget = "switch"; label = "Enable @name@"; group = "SilverBullet"; description = "Run the SilverBullet Markdown knowledge base.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "SilverBullet"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 3001;

      # @option widget = "text"; label = "Subdomain"; group = "SilverBullet"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "silverbullet";

      # @option widget = "text"; label = "Space directory"; group = "Storage";
      ojuny.@optionPath@.space_dir = "/var/lib/silverbullet";

      # @option widget = "text"; label = "Environment file"; group = "Access"; advanced = true; nullable = true; description = "Optional environment file with SB_USER or SB_AUTH_TOKEN.";
      ojuny.@optionPath@.env_file = null;

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "SilverBullet"; advanced = true;
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
