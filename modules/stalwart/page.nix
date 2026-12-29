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
      # @option widget = "switch"; label = "Enable @name@"; group = "Stalwart"; description = "Run the Stalwart all-in-one mail and collaboration server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Web admin port"; group = "Stalwart"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8084;

      # @option widget = "text"; label = "Subdomain"; group = "Stalwart"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "stalwart";

      # @option widget = "spin"; label = "SMTP port"; group = "Mail"; min = 1; max = 65535;
      ojuny.@optionPath@.smtp_port = 25;

      # @option widget = "spin"; label = "Submission port"; group = "Mail"; min = 1; max = 65535;
      ojuny.@optionPath@.submission_port = 587;

      # @option widget = "spin"; label = "IMAP port"; group = "Mail"; min = 1; max = 65535;
      ojuny.@optionPath@.imap_port = 143;

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/stalwart";

      # @option widget = "switch"; label = "Open mail ports"; group = "Mail"; description = "Open the configured SMTP, submission and IMAP ports in the firewall.";
      ojuny.@optionPath@.open_firewall = true;
    };
  };
}
