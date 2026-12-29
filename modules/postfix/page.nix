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
      # @option widget = "switch"; label = "Enable Postfix"; group = "Postfix";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Host label"; group = "Postfix";
      ojuny.@optionPath@.host_name = "mail";

      # @option widget = "text"; label = "My hostname"; group = "Postfix";
      ojuny.@optionPath@.myhostname = "mail.localhost";

      # @option widget = "dropdown"; label = "Exposure"; group = "Postfix"; choices = [ "local" "vpn-only" "direct" ];
      ojuny.@optionPath@.expose = "local";

      # @option widget = "switch"; label = "Submission on 587"; group = "Submission";
      ojuny.@optionPath@.enable_submission = false;

      # @option widget = "switch"; label = "Submissions on 465"; group = "Submission";
      ojuny.@optionPath@.enable_submissions = false;

      # @option widget = "text"; label = "TLS certificate file"; group = "TLS"; nullable = true;
      ojuny.@optionPath@.tls_cert_file = null;

      # @option widget = "text"; label = "TLS key file"; group = "TLS"; nullable = true;
      ojuny.@optionPath@.tls_key_file = null;

      # @option widget = "text"; label = "Relay host"; group = "Relay"; nullable = true;
      ojuny.@optionPath@.relay_host = null;

      # @option widget = "list"; label = "Relay domains"; itemLabel = "Domain"; addLabel = "Add domain"; group = "Relay";
      ojuny.@optionPath@.relay_domains = [ ];

      # @option widget = "spin"; label = "Message size limit"; group = "Postfix"; min = 1; unit = "bytes";
      ojuny.@optionPath@.message_size_limit = 10240000;

      # @option widget = "text"; label = "Postmaster alias"; group = "Postfix";
      ojuny.@optionPath@.postmaster_alias = "root";

      # @option widget = "switch"; label = "Set system sendmail"; group = "Postfix";
      ojuny.@optionPath@.set_sendmail = true;

      # @option widget = "switch"; label = "Open firewall"; group = "Postfix";
      ojuny.@optionPath@.open_firewall = false;
    };
  };
}
