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
      # @option widget = "switch"; label = "Enable @name@"; group = "Mosquitto"; description = "Run the shared Mosquitto MQTT broker.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "MQTT port"; group = "Mosquitto"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 1883;

      # @option widget = "text"; label = "Listen address"; group = "Mosquitto"; advanced = true; description = "Address the broker listens on. Use 127.0.0.1 for local-only or 0.0.0.0 for LAN devices.";
      ojuny.@optionPath@.listen_address = "127.0.0.1";

      # @option widget = "text"; label = "Broker username"; group = "Access";
      ojuny.@optionPath@.username = "ojuny";

      # @option widget = "text"; label = "Password file"; group = "Secrets"; advanced = true; description = "File containing the plain-text password for the broker user.";
      ojuny.@optionPath@.password_file = "/var/lib/ojuny/mosquitto/password";

      # @option widget = "switch"; label = "Generate password"; group = "Secrets"; description = "Generate the password file when it is missing.";
      ojuny.@optionPath@.generate_password = true;

      # @option widget = "switch"; label = "Allow anonymous"; group = "Access"; description = "Allow clients without a username and password. Keep disabled on shared networks.";
      ojuny.@optionPath@.allow_anonymous = false;

      # @option widget = "switch"; label = "Persistence"; group = "Mosquitto"; description = "Persist subscriptions and retained messages in the data directory.";
      ojuny.@optionPath@.persistence = true;

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/mosquitto";

      # @option widget = "list"; label = "User ACL"; itemLabel = "ACL"; addLabel = "Add ACL"; group = "Access"; description = "Topic ACL entries for the broker user.";
      ojuny.@optionPath@.acl = [
        "readwrite #"
      ];
    };
  };
}
