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
      # @option widget = "switch"; label = "Enable @name@"; group = "Maddy"; description = "Run Maddy as an all-in-one SMTP and IMAP mail server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Hostname"; group = "Mail"; description = "FQDN reported by Maddy as its hostname.";
      ojuny.@optionPath@.hostname = "mail.localhost";

      # @option widget = "text"; label = "Primary domain"; group = "Mail"; description = "Primary mail domain used for local delivery and DKIM.";
      ojuny.@optionPath@.primary_domain = "localhost";

      # @option widget = "list"; label = "Local domains"; itemLabel = "Domain"; addLabel = "Add domain"; group = "Mail"; description = "Mail domains accepted for local delivery. The default tracks primary_domain.";
      ojuny.@optionPath@.local_domains = [ "$(primary_domain)" ];

      # @option widget = "text"; label = "TLS certificate file"; group = "TLS"; advanced = true; nullable = true; description = "PEM certificate chain file for SMTP and IMAP TLS. Requires tls_key_file.";
      ojuny.@optionPath@.tls_cert_file = null;

      # @option widget = "text"; label = "TLS key file"; group = "TLS"; advanced = true; nullable = true; description = "PEM private key file for SMTP and IMAP TLS. Requires tls_cert_file.";
      ojuny.@optionPath@.tls_key_file = null;

      # @option widget = "switch"; label = "Open firewall"; group = "Maddy"; advanced = true; description = "Open SMTP submission and IMAP ports in the firewall.";
      ojuny.@optionPath@.open_firewall = false;
    };
  };
}
