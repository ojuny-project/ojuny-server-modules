{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "buildbot-worker: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "buildbot-worker";
    resolvedOptionPath = if optionPath != null then optionPath else "buildbot_worker";
    cfg = config.ojuny.${resolvedOptionPath};
    master = config.ojuny.buildbot_master;
    masterUrl =
      if cfg.master_url != null then cfg.master_url else "127.0.0.1:${toString master.pb_port}";
    workerName = if cfg.worker_name != null then cfg.worker_name else master.worker_name;
    passwordFile =
      if cfg.worker_password_file != null then cfg.worker_password_file else master.worker_password_file;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a Buildbot worker node for the shared master.";
      };

      work_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/buildbot-worker";
        description = "Home and working directory for the Buildbot worker.";
      };

      master_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Buildbot master host:port. Null uses the local buildbot-master pb_port.";
      };

      worker_name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Worker name. Null uses the buildbot-master worker_name.";
      };

      worker_password_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "File containing the worker password. Null uses the buildbot-master password file.";
      };

      keepalive = lib.mkOption {
        type = lib.types.ints.positive;
        default = 600;
        description = "Seconds between worker keepalive messages.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = master.enable;
          message = "Buildbot worker requires the buildbot-master module to be enabled.";
        }
      ];

      users.users.bbworker.extraGroups = lib.mkAfter [ "buildbot" ];

      systemd.tmpfiles.rules = [
        "d ${cfg.work_dir} 0750 bbworker bbworker -"
      ];

      systemd.services.buildbot-worker = {
        requires = lib.optionals master.enable [ "ojuny-buildbot-secrets.service" ];
        after = lib.optionals master.enable [ "ojuny-buildbot-secrets.service" ];
      };

      services.buildbot-worker = {
        enable = true;
        home = cfg.work_dir;
        buildbotDir = "${cfg.work_dir}/worker";
        inherit (cfg) keepalive;
        masterUrl = masterUrl;
        workerUser = workerName;
        workerPassFile = passwordFile;
        hostMessage = "Ojuny Buildbot worker";
        adminMessage = "Ojuny";
        packages = [
          pkgs.git
          pkgs.nix
          pkgs.coreutils
          pkgs.bash
          pkgs.curl
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Buildbot worker";
        description = "Continuous integration worker node";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        proxy.enable = false;
        dns.enable = false;
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
