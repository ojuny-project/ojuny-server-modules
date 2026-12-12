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
      # @option widget = "switch"; label = "Enable @name@"; group = "Nextcloud"; description = "Run Nextcloud with files, WebDAV, calendars, contacts and document editing.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Nextcloud"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "cloud";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname. The reverse proxy serves it with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Nextcloud"; min = 1; max = 65535; advanced = true; description = "Loopback port used by the Nextcloud internal web server.";
      ojuny.@optionPath@.port = 8085;

      # @option widget = "text"; label = "Maximum upload"; group = "Nextcloud"; advanced = true; description = "Maximum upload size.";
      ojuny.@optionPath@.max_upload_size = "16G";
    };
  };
}
