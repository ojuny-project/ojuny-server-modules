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
      # @option widget = "switch"; label = "Enable @name@"; group = "SFTPGo"; description = "Run SFTPGo for SFTP, WebDAV, FTP and web file management.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web admin port"; group = "SFTPGo"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8082;

      # @option widget = "text"; label = "Subdomain"; group = "SFTPGo"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "sftpgo";

      # @option widget = "dropdown"; label = "Exposure"; group = "SFTPGo"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/sftpgo";

      # @option widget = "spin"; label = "SFTP port"; group = "Transfers"; min = 0; max = 65535;
      ojuny.@optionPath@.sftp_port = 2022;

      # @option widget = "text"; label = "SFTP bind address"; group = "Transfers"; advanced = true;
      ojuny.@optionPath@.sftp_bind = "0.0.0.0";

      # @option widget = "spin"; label = "WebDAV port"; group = "Transfers"; min = 0; max = 65535;
      ojuny.@optionPath@.webdav_port = 10080;

      # @option widget = "spin"; label = "FTP port"; group = "Transfers"; min = 0; max = 65535; description = "Zero disables FTP.";
      ojuny.@optionPath@.ftp_port = 0;
    };
  };
}
