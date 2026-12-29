{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "backrest: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "backrest";
    resolvedOptionPath = if optionPath != null then optionPath else "backrest";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    configFile = if cfg.config_file != null then cfg.config_file else "${cfg.data_dir}/config.json";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Backrest, the restic backup web UI and scheduler.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9898;
        description = "Backrest web UI and API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "backrest";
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
        description = "Expose Backrest directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/backrest";
        description = "Backrest state directory containing config, operation logs and authentication data.";
      };

      cache_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/cache/backrest";
        description = "Backrest cache directory.";
      };

      config_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Backrest config file path. Null uses <data_dir>/config.json.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Backrest with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.backrest = { };
      users.users.backrest = {
        isSystemUser = true;
        group = "backrest";
        home = cfg.data_dir;
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0700 backrest backrest -"
        "d ${cfg.cache_dir} 0700 backrest backrest -"
      ];

      systemd.services.backrest = {
        description = "Backrest restic backup web UI and scheduler";
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        environment = {
          BACKREST_DATA = cfg.data_dir;
          BACKREST_CONFIG = configFile;
          BACKREST_PORT = "${bind}:${toString cfg.port}";
          BACKREST_RESTIC_COMMAND = "${pkgs.restic}/bin/restic";
          XDG_CACHE_HOME = cfg.cache_dir;
          HOME = cfg.data_dir;
          TMPDIR = "/tmp";
        };
        serviceConfig = {
          ExecStart = "${pkgs.backrest}/bin/backrest";
          User = "backrest";
          Group = "backrest";
          WorkingDirectory = cfg.data_dir;
          Restart = "always";
          RestartSec = "5s";
          PrivateTmp = true;
          NoNewPrivileges = true;
          UMask = "0077";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Backrest";
        description = "Restic backup web UI and scheduler";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Services";
      };
    };
  }
