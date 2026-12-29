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
      # @option widget = "switch"; label = "Enable @name@"; group = "Calibre-Web"; description = "Run Calibre-Web for an existing Calibre library.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Calibre-Web"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "books";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Calibre-Web"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8083;

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/calibre-web";

      # @option widget = "text"; label = "Calibre library directory"; group = "Paths"; nullable = true; description = "Existing Calibre library directory containing metadata.db. Empty uses the media stack books path when available.";
      ojuny.@optionPath@.library_dir = null;

      # @option widget = "switch"; label = "Book conversion"; group = "Features"; description = "Enable ebook conversion through the packaged Calibre tools.";
      ojuny.@optionPath@.enable_conversion = true;

      # @option widget = "switch"; label = "Kepubify"; group = "Features"; description = "Enable kepub conversion for Kobo readers.";
      ojuny.@optionPath@.enable_kepubify = true;

      # @option widget = "switch"; label = "Book uploading"; group = "Features"; description = "Allow books to be uploaded through Calibre-Web.";
      ojuny.@optionPath@.enable_uploading = false;
    };
  };
}
