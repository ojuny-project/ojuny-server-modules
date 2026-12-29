{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "postfix: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "postfix";
    resolvedOptionPath = if optionPath != null then optionPath else "postfix";
    cfg = config.ojuny.${resolvedOptionPath};
    tlsConfigured = cfg.tls_cert_file != null && cfg.tls_key_file != null;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Postfix for SMTP delivery and client submission.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "mail";
        description = "Mail host label used in the service registry and default myhostname.";
      };

      myhostname = lib.mkOption {
        type = lib.types.str;
        default = "mail.localhost";
        description = "Postfix myhostname FQDN.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "vpn-only"
          "direct"
        ];
        default = "local";
        description = "How SMTP is reachable from outside the host.";
      };

      enable_submission = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable SMTP submission with STARTTLS on port 587.";
      };

      enable_submissions = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable implicit TLS submission on port 465.";
      };

      tls_cert_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Certificate chain file for Postfix TLS.";
      };

      tls_key_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Private key file for Postfix TLS.";
      };

      relay_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional smarthost relay, for example [smtp.example.com]:587.";
      };

      relay_domains = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Domains relayed to another transport.";
      };

      message_size_limit = lib.mkOption {
        type = lib.types.ints.positive;
        default = 10240000;
        description = "Maximum message size in bytes.";
      };

      postmaster_alias = lib.mkOption {
        type = lib.types.str;
        default = "root";
        description = "Local recipient for postmaster mail.";
      };

      set_sendmail = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Use Postfix as the system sendmail binary.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Open Postfix SMTP and enabled submission ports in the firewall.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = (cfg.tls_cert_file == null) == (cfg.tls_key_file == null);
          message = "Postfix tls_cert_file and tls_key_file must be set together.";
        }
        {
          assertion = !(cfg.enable_submission || cfg.enable_submissions) || tlsConfigured;
          message = "Postfix submission requires tls_cert_file and tls_key_file.";
        }
      ];

      services.postfix = {
        enable = true;
        setSendmail = cfg.set_sendmail;
        enableSmtp = true;
        enableSubmission = cfg.enable_submission;
        enableSubmissions = cfg.enable_submissions;
        postmasterAlias = cfg.postmaster_alias;
        settings.main = lib.mkMerge [
          {
            myhostname = cfg.myhostname;
            message_size_limit = cfg.message_size_limit;
          }
          (lib.optionalAttrs (cfg.relay_host != null) {
            relayhost = [ cfg.relay_host ];
          })
          (lib.optionalAttrs (cfg.relay_domains != [ ]) {
            relay_domains = cfg.relay_domains;
          })
          (lib.optionalAttrs tlsConfigured {
            smtpd_tls_chain_files = [
              cfg.tls_key_file
              cfg.tls_cert_file
            ];
            smtpd_tls_security_level = "may";
          })
        ];
      };

      networking.firewall.allowedTCPPorts = lib.optionals cfg.open_firewall (
        [ 25 ]
        ++ lib.optionals cfg.enable_submission [ 587 ]
        ++ lib.optionals cfg.enable_submissions [ 465 ]
      );

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Postfix";
        description = "SMTP mail delivery and submission server";
        port = 25;
        protocol = "tcp";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.enable = false;
      };
    };
  }
