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
      # @option widget = "switch"; label = "Enable @name@"; group = "Audiobookshelf"; description = "Run the Audiobookshelf audiobook and podcast server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Audiobookshelf"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8000;

      # @option widget = "text"; label = "Subdomain"; group = "Audiobookshelf"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "audiobookshelf";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Audiobookshelf"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Audiobookshelf"; advanced = true; description = "Directory name under /var/lib.";
      ojuny.@optionPath@.data_dir = "audiobookshelf";

      # @option widget = "text"; label = "Library directory"; group = "Audiobookshelf";
      ojuny.@optionPath@.library_dir = "/var/lib/ojuny/media/audiobooks";
    };
  };
}
