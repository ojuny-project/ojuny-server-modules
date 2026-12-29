{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "maddy: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "maddy";
    resolvedOptionPath = if optionPath != null then optionPath else "maddy";
    cfg = config.ojuny.${resolvedOptionPath};
    useTls = cfg.tls_cert_file != null;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Maddy as an all-in-one SMTP and IMAP mail server.";
      };

      hostname = lib.mkOption {
        type = lib.types.str;
        default = "mail.localhost";
        description = "FQDN reported by Maddy as its hostname.";
      };

      primary_domain = lib.mkOption {
        type = lib.types.str;
        default = "localhost";
        description = "Primary mail domain used for local delivery and DKIM.";
      };

      local_domains = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "$(primary_domain)" ];
        description = "Mail domains accepted for local delivery. The default tracks primary_domain.";
      };

      tls_cert_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "PEM certificate chain file for SMTP and IMAP TLS. Requires tls_key_file.";
      };

      tls_key_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "PEM private key file for SMTP and IMAP TLS. Requires tls_cert_file.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Open SMTP submission and IMAP ports in the firewall.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = (cfg.tls_cert_file == null) == (cfg.tls_key_file == null);
        message = "ojuny.${resolvedOptionPath}.tls_cert_file and tls_key_file must be set together.";
      };

      services.maddy = lib.mkIf cfg.enable {
        enable = true;
        hostname = cfg.hostname;
        primaryDomain = cfg.primary_domain;
        localDomains = cfg.local_domains;
        openFirewall = cfg.open_firewall;
        tls = {
          loader = if useTls then "file" else "off";
          certificates = lib.optionals useTls [
            {
              certPath = cfg.tls_cert_file;
              keyPath = cfg.tls_key_file;
            }
          ];
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Maddy";
        description = "SMTP and IMAP mail server";
        port = 25;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
