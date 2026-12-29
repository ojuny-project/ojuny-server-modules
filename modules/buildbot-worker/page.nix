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
      # @option widget = "switch"; label = "Enable @name@"; group = "Buildbot worker"; description = "Run a Buildbot worker node for the shared master.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Work directory"; group = "Buildbot worker";
      ojuny.@optionPath@.work_dir = "/var/lib/ojuny/buildbot-worker";

      # @option widget = "text"; label = "Master URL"; group = "Buildbot worker"; nullable = true; description = "Master host:port. Null uses the local buildbot-master worker protocol port.";
      ojuny.@optionPath@.master_url = null;

      # @option widget = "text"; label = "Worker name"; group = "Buildbot worker"; nullable = true;
      ojuny.@optionPath@.worker_name = null;

      # @option widget = "text"; label = "Worker password file"; group = "Buildbot worker"; advanced = true; nullable = true;
      ojuny.@optionPath@.worker_password_file = null;

      # @option widget = "spin"; label = "Keepalive"; group = "Buildbot worker"; min = 30; max = 3600; advanced = true;
      ojuny.@optionPath@.keepalive = 600;
    };
  };
}
