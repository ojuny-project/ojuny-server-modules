{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "hydra: instance must be null for a service module"
else
{ config, lib, pkgs, ... }:
let
  resolvedName = if name != null then name else "hydra";
  resolvedOptionPath = if optionPath != null then optionPath else "hydra";
  cfg = config.ojuny.${resolvedOptionPath};
  ojuny = config.ojuny;
  admin = ojuny.primaryUser;

  activeJobsets = lib.filter (jobset: jobset.name != "" && jobset.flake != "") cfg.jobsets;

  jobsets = lib.listToAttrs (
    map (
      jobset:
      lib.nameValuePair jobset.name {
        enabled = if jobset.enabled then 1 else 0;
        type = 1;
        flake = jobset.flake;
        description = "Ojuny Home Server CI for ${jobset.name}";
        checkinterval = jobset.checkinterval;
        schedulingshares = jobset.schedulingshares;
        emailoverride = "";
        keepnr = jobset.keepnr;
      }
    ) activeJobsets
  );

  jobsetsJson = pkgs.writeText "ojuny-home-server-jobsets.json" (builtins.toJSON jobsets);

  hydraPackage = config.services.hydra.package;
  postgresqlPackage = config.services.postgresql.package;

  hydraUrl =
    if cfg.expose == "proxy" then
      "http://${cfg.host_name}.${config.networking.hostName}.${config.ojuny.domain}"
    else
      "http://${config.ojuny.network.address}:${toString cfg.port}";
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Hydra on this host.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 3000;
      description = "Hydra web port.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "hydra";
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };

    expose = lib.mkOption {
      type = lib.types.enum [
        "direct"
        "proxy"
      ];
      default = "proxy";
      description = "Expose Hydra directly or through the reverse proxy.";
    };

    admin_password_hash = lib.mkOption {
      type = lib.types.str;
      default = "!";
      description = "Argon2id hash for the Hydra administrator. A locked value is the default.";
    };

    max_jobs = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 0;
      description = "Cap on concurrent builder jobs. Zero uses dynamic PSI scheduling.";
    };

    max_output_size = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 0;
      description = "Per-output NAR size limit in bytes. Zero disables the cap.";
    };

    minimum_disk_free = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 20;
      description = "Stop the queue runner below this many GiB free.";
    };

    minimum_disk_free_evaluator = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 10;
      description = "Stop the evaluator below this many GiB free.";
    };

    use_substitutes = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Allow Hydra to use substitutes.";
    };

    jobsets = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            name = lib.mkOption {
              type = lib.types.str;
              default = "";
              description = "Jobset name.";
            };

            flake = lib.mkOption {
              type = lib.types.str;
              default = "";
              description = "Flake reference or Git URL.";
            };

            checkinterval = lib.mkOption {
              type = lib.types.int;
              default = 300;
              description = "Seconds between evaluations.";
            };

            enabled = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Enable the jobset.";
            };

            schedulingshares = lib.mkOption {
              type = lib.types.int;
              default = 100;
              description = "Hydra scheduling shares.";
            };

            keepnr = lib.mkOption {
              type = lib.types.int;
              default = 3;
              description = "Number of evaluations to keep.";
            };
          };
        }
      );
      default = [
        {
          name = "ojuny-template";
          flake = "github:ojuny-project/ojuny-template";
          checkinterval = 300;
          enabled = true;
          schedulingshares = 100;
          keepnr = 3;
        }
      ];
      description = "Hydra jobsets. Replace the default flake to test a fork.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = lib.length (lib.unique (map (jobset: jobset.name) activeJobsets)) == lib.length activeJobsets;
        message = "Hydra jobset names must be unique.";
      }
      {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.hydra.expose = \"proxy\" requires the reverse proxy to be enabled.";
      }
    ];

    warnings = lib.optional (lib.length activeJobsets != lib.length cfg.jobsets) "Ignoring incomplete Hydra jobset rows; each jobset needs both a name and a flake.";

    services.hydra = {
      enable = true;
      hydraURL = hydraUrl;
      notificationSender = "hydra@${config.networking.hostName}";
      port = cfg.port;
      listenHost = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
      useSubstitutes = cfg.use_substitutes;
      minimumDiskFree = cfg.minimum_disk_free;
      minimumDiskFreeEvaluator = cfg.minimum_disk_free_evaluator;

      queueRunner.settings = {
        maxOutputSize = cfg.max_output_size;
        machineFreeFn = if cfg.max_jobs > 0 then "DynamicWithMaxJobLimit" else "Dynamic";
      };
    };

    services.hydra-builder = {
      enable = true;
      queueRunnerAddr = "http://[::1]:${toString config.services.hydra.queueRunner.grpc.port}";
      settings = {
        buildCores = 0;
        maxJobs = lib.mkIf (cfg.max_jobs > 0) cfg.max_jobs;
      };
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Hydra";
      description = "Nix build server";
      port = cfg.port;
      protocol = "http";
      hostName = cfg.host_name;
      expose = cfg.expose;
      dashboard.category = "Build";
    };

    systemd.services.ojuny-hydra-jobsets = {
      description = "Upsert the Ojuny Hydra project and declarative jobsets";
      after = [
        "hydra-init.service"
        "hydra-server.service"
        "postgresql.service"
      ];
      requires = [
        "hydra-init.service"
        "postgresql.service"
      ];
      wantedBy = [ "multi-user.target" ];
      path = [
        pkgs.coreutils
        pkgs.nix
        hydraPackage
        postgresqlPackage
      ];
      serviceConfig = {
        Type = "oneshot";
        User = "hydra";
        Group = "hydra";
      };
      script = ''
        set -eu
        hash='${cfg.admin_password_hash}'

        if ! hydra-create-user "${admin}" --password-hash "$hash" --role admin; then
          echo "warning: could not create or update the Hydra administrator" >&2
        fi

        psql -d hydra -v ON_ERROR_STOP=1 -c "
          INSERT INTO Projects (name, displayName, description, enabled, hidden, owner)
          VALUES ('ojuny', 'Ojuny', 'Ojuny Home Server', 1, 0, '${admin}')
          ON CONFLICT (name) DO UPDATE SET
            displayName = EXCLUDED.displayName,
            description = EXCLUDED.description,
            enabled = 1,
            hidden = 0,
            owner = EXCLUDED.owner;
        "

        hydra-prepare-declarative-jobset ojuny ${jobsetsJson}
      '';
    };

    systemd.timers.ojuny-hydra-jobsets = {
      description = "Refresh the Ojuny Hydra jobsets daily";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
    };
  };
}
