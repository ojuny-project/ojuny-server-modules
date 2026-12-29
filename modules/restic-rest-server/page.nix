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
      # @option widget = "switch"; label = "Enable Restic REST server"; group = "Restic";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Host label"; group = "Restic";
      ojuny.@optionPath@.host_name = "restic";

      # @option widget = "spin"; label = "Port"; group = "Restic"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8000;

      # @option widget = "text"; label = "Bind address"; group = "Restic";
      ojuny.@optionPath@.bind_address = "127.0.0.1";

      # @option widget = "dropdown"; label = "Exposure"; group = "Restic"; choices = [ "local" "vpn-only" "direct" ];
      ojuny.@optionPath@.expose = "local";

      # @option widget = "text"; label = "Data directory"; group = "Storage";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/restic-rest-server";

      # @option widget = "switch"; label = "Append-only mode"; group = "Restic";
      ojuny.@optionPath@.append_only = false;

      # @option widget = "switch"; label = "Private repositories"; group = "Restic";
      ojuny.@optionPath@.private_repos = false;

      # @option widget = "switch"; label = "Prometheus metrics"; group = "Restic"; advanced = true;
      ojuny.@optionPath@.prometheus = false;

      # @option widget = "text"; label = "htpasswd file"; group = "Access"; nullable = true;
      ojuny.@optionPath@.htpasswd_file = null;

      # @option widget = "switch"; label = "Open firewall"; group = "Restic";
      ojuny.@optionPath@.open_firewall = false;
    };
  };
}
