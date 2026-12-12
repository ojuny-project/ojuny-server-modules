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
      # @option widget = "switch"; label = "Enable qBittorrent"; group = "Downloads"; description = "Run qBittorrent as the media download client.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "WebUI port"; group = "Downloads"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8080;

      # @option widget = "text"; label = "Subdomain"; group = "Downloads";
      ojuny.@optionPath@.host_name = "qbt";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "text"; label = "Profile directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.profile_dir = "/var/lib/ojuny/qbittorrent";

      # @option widget = "text"; label = "Password file"; group = "Access"; advanced = true; description = "File containing QBITTORRENT_PASSWORD.";
      ojuny.@optionPath@.password_file = "/var/lib/ojuny/qbittorrent/admin.env";
    };
  };
}
