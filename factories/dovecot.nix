{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "dovecot: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "dovecot";
    resolvedOptionPath = if optionPath != null then optionPath else "dovecot";
    cfg = config.ojuny.${resolvedOptionPath};
    dovecotPackage = pkgs.dovecot;
    postfixEnabled = config.services.postfix.enable;
    protocols =
      lib.optional cfg.enable_imap "imap" ++ lib.optional cfg.enable_pop3 "pop3" ++ [ "lmtp" ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Dovecot as the IMAP and POP3 mailbox server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "dovecot";
        description = "DNS label used for the mail service record.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "local"
        ];
        default = "direct";
        description = "Open the mail ports on the server interface directly or keep them local only.";
      };

      mail_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/vmail";
        description = "Root directory holding user maildirs.";
      };

      enable_imap = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable IMAP mail access.";
      };

      enable_pop3 = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable POP3 mail access.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.dovecot2 = {
        enable = true;
        package = dovecotPackage;
        enablePAM = true;
        settings = {
          dovecot_config_version = dovecotPackage.version;
          dovecot_storage_version = dovecotPackage.version;
          protocols = protocols;
          mail_driver = "maildir";
          mail_path = "${cfg.mail_dir}/%{user}";
          mail_uid = "vmail";
          mail_gid = "vmail";
          auth_mechanisms = [
            "plain"
            "login"
          ];
        }
        // lib.optionalAttrs postfixEnabled {
          service = [
            {
              _section.name = "lmtp";
              "unix_listener lmtp" = {
                mode = "0660";
                user = "postfix";
                group = "postfix";
              };
            }
          ];
        };
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.mail_dir} 0700 vmail vmail -"
      ];

      networking.firewall = lib.mkIf (cfg.expose == "direct") {
        allowedTCPPorts = [
          110
          143
          993
          995
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Dovecot";
        description = "IMAP and POP3 mail server";
        port = 143;
        protocol = "tcp";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
