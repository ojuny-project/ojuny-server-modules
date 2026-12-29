{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "buildbot-master: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "buildbot-master";
    resolvedOptionPath = if optionPath != null then optionPath else "buildbot_master";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    scheme = if cfg.public_host != null && config.ojuny.proxy.tls then "https" else "http";
    buildbotUrl =
      if cfg.public_host != null then "${scheme}://${cfg.public_host}/" else "http://${fqdn}/";

    commandArgs = lib.concatMapStringsSep ", " (arg: builtins.toJSON arg) cfg.build_command;
    workers = [
      "worker.Worker(${builtins.toJSON cfg.worker_name}, open(${builtins.toJSON cfg.worker_password_file}, encoding='utf-8').read().strip())"
    ];
    schedulers = [
      "schedulers.SingleBranchScheduler(name='all', change_filter=util.ChangeFilter(branch=${builtins.toJSON cfg.branch}, project=${builtins.toJSON cfg.builder_name}), treeStableTimer=None, builderNames=[${builtins.toJSON cfg.builder_name}])"
      "schedulers.ForceScheduler(name='force', builderNames=[${builtins.toJSON cfg.builder_name}])"
    ];
    builders = [
      "util.BuilderConfig(name=${builtins.toJSON cfg.builder_name}, workernames=[${builtins.toJSON cfg.worker_name}], factory=factory)"
    ];
    factorySteps = [
      "steps.Git(repourl=${builtins.toJSON cfg.repository}, branch=${builtins.toJSON cfg.branch}, mode='incremental', submodules=True)"
      "steps.ShellCommand(name='Run build', command=[${commandArgs}])"
    ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Buildbot continuous integration controller.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8010;
        description = "Buildbot web UI and API port.";
      };

      pb_port = lib.mkOption {
        type = lib.types.port;
        default = 9989;
        description = "Buildbot worker protocol port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "buildbot";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose the Buildbot web UI directly or through the reverse proxy.";
      };

      repository = lib.mkOption {
        type = lib.types.str;
        default = "https://github.com/ojuny-project/ojuny-template.git";
        description = "Git repository fetched by the default builder.";
      };

      branch = lib.mkOption {
        type = lib.types.str;
        default = "main";
        description = "Git branch built by the default builder.";
      };

      build_command = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "nix"
          "flake"
          "check"
        ];
        description = "Command and arguments executed by the default builder after checkout.";
      };

      builder_name = lib.mkOption {
        type = lib.types.str;
        default = "ojuny";
        description = "Builder name used in the default Buildbot configuration.";
      };

      worker_name = lib.mkOption {
        type = lib.types.str;
        default = "ojuny-worker";
        description = "Worker name allowed to connect to this Buildbot master.";
      };

      worker_password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/buildbot/worker-password";
        description = "File containing the worker password shared with buildbot-worker.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Buildbot with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "Buildbot requires the shared PostgreSQL service to be enabled.";
        }
        {
          assertion = cfg.repository != "" && cfg.branch != "";
          message = "Buildbot requires a repository and branch for the default builder.";
        }
      ];

      services.postgresql.ensureDatabases = lib.mkAfter [ "buildbot" ];
      services.postgresql.ensureUsers = lib.mkAfter [
        {
          name = "buildbot";
          ensureDBOwnership = true;
        }
      ];

      systemd.services.ojuny-buildbot-secrets = {
        description = "Generate the Buildbot worker password";
        wantedBy = [ "multi-user.target" ];
        before = [ "buildbot-master.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0027";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.worker_password_file}
          install -d -m 0750 -o root -g buildbot "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf '%s' "$(openssl rand -hex 24)" > "$file"
          fi
          chown root:buildbot "$file"
          chmod 0640 "$file"
        '';
      };

      systemd.services.buildbot-master = {
        requires = [
          "postgresql.service"
          "ojuny-buildbot-secrets.service"
        ];
        after = [
          "postgresql.service"
          "ojuny-buildbot-secrets.service"
        ];
      };

      services.buildbot-master = {
        enable = true;
        port = cfg.port;
        pbPort = cfg.pb_port;
        listenAddress = bind;
        buildbotUrl = buildbotUrl;
        title = "Ojuny Buildbot";
        titleUrl = "Ojuny";
        dbUrl = "postgresql:///buildbot?host=/run/postgresql";
        pythonPackages = ps: [ ps.psycopg2 ];
        packages = [
          pkgs.git
          pkgs.nix
          pkgs.coreutils
        ];
        inherit
          workers
          schedulers
          builders
          factorySteps
          ;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Buildbot";
        description = "Continuous integration controller";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Build";
      };
    };
  }
