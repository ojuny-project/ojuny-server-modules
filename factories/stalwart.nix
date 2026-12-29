{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "stalwart: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "stalwart";
    resolvedOptionPath = if optionPath != null then optionPath else "stalwart";
    cfg = config.ojuny.${resolvedOptionPath};
    fqdn = "${cfg.host_name}.${config.networking.hostName}.${config.ojuny.domain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Stalwart all-in-one mail and collaboration server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8084;
        description = "Stalwart HTTP listener and web admin port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "stalwart";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      smtp_port = lib.mkOption {
        type = lib.types.port;
        default = 25;
        description = "SMTP listener port.";
      };

      submission_port = lib.mkOption {
        type = lib.types.port;
        default = 587;
        description = "Submission listener port.";
      };

      imap_port = lib.mkOption {
        type = lib.types.port;
        default = 143;
        description = "IMAP listener port.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/stalwart";
        description = "Stalwart data directory.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open the configured SMTP, submission and IMAP ports in the firewall.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Stalwart requires the reverse proxy to be enabled.";
        }
      ];

      services.stalwart = {
        enable = true;
        stateVersion = config.system.stateVersion;
        dataDir = cfg.data_dir;
        openFirewall = cfg.open_firewall;
        settings = {
          server.hostname = fqdn;
          server.listener = {
            http = {
              bind = [ "127.0.0.1:${toString cfg.port}" ];
              protocol = "http";
            };
            smtp = {
              bind = [ "0.0.0.0:${toString cfg.smtp_port}" ];
              protocol = "smtp";
            };
            submission = {
              bind = [ "0.0.0.0:${toString cfg.submission_port}" ];
              protocol = "smtp";
            };
            imap = {
              bind = [ "0.0.0.0:${toString cfg.imap_port}" ];
              protocol = "imap";
            };
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Stalwart";
        description = "All-in-one mail and collaboration server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Mail";
      };
    };
  }
