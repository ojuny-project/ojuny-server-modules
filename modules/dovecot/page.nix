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
      # @option widget = "switch"; label = "Enable @name@"; group = "Dovecot"; description = "Run Dovecot as the IMAP and POP3 mailbox server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "DNS label"; group = "Dovecot"; description = "DNS label used for the mail service record.";
      ojuny.@optionPath@.host_name = "dovecot";

      # @option widget = "dropdown"; label = "Exposure"; group = "Dovecot"; choices = [ "direct" "local" ]; description = "Open the mail ports on the server interface directly or keep them local only.";
      ojuny.@optionPath@.expose = "direct";

      # @option widget = "text"; label = "Mail directory"; group = "Paths"; description = "Root directory holding user maildirs.";
      ojuny.@optionPath@.mail_dir = "/var/vmail";

      # @option widget = "switch"; label = "IMAP"; group = "Protocols"; description = "Enable IMAP mail access.";
      ojuny.@optionPath@.enable_imap = true;

      # @option widget = "switch"; label = "POP3"; group = "Protocols"; description = "Enable POP3 mail access.";
      ojuny.@optionPath@.enable_pop3 = true;
    };
  };
}
