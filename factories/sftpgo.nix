{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "sftpgo: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "sftpgo";
    resolvedOptionPath = if optionPath != null then optionPath else "sftpgo";
    cfg = config.ojuny.${resolvedOptionPath};
    webBind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run SFTPGo for SFTP, WebDAV, FTP and web file management.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
        description = "SFTPGo web admin and web client port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "sftpgo";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the SFTPGo web UI directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/sftpgo";
        description = "SFTPGo data directory.";
      };

      sftp_port = lib.mkOption {
        type = lib.types.port;
        default = 2022;
        description = "SFTP server port. Zero disables SFTP.";
      };

      sftp_bind = lib.mkOption {
        type = lib.types.str;
        default = "0.0.0.0";
        description = "SFTP listen address.";
      };

      webdav_port = lib.mkOption {
        type = lib.types.port;
        default = 10080;
        description = "WebDAV server port. Zero disables WebDAV.";
      };

      ftp_port = lib.mkOption {
        type = lib.types.port;
        default = 0;
        description = "FTP server port. Zero disables FTP.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.sftpgo.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0700 sftpgo sftpgo -"
      ];

      services.sftpgo = {
        enable = true;
        dataDir = cfg.data_dir;
        settings = {
          data_provider = {
            driver = "sqlite";
            name = "${cfg.data_dir}/sftpgo.db";
          };

          httpd.bindings = [
            {
              address = webBind;
              port = cfg.port;
              enable_https = false;
              enable_web_admin = true;
              enable_web_client = true;
            }
          ];

          sftpd.bindings = lib.optional (cfg.sftp_port != 0) {
            address = cfg.sftp_bind;
            port = cfg.sftp_port;
          };

          webdavd.bindings = lib.optional (cfg.webdav_port != 0) {
            address = "0.0.0.0";
            port = cfg.webdav_port;
          };

          ftpd.bindings = lib.optional (cfg.ftp_port != 0) {
            address = "0.0.0.0";
            port = cfg.ftp_port;
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "SFTPGo";
        description = "Web admin and SFTP file transfer server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Files";
      };
    };
  }
