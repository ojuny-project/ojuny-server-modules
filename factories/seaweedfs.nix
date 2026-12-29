{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "seaweedfs: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "seaweedfs";
    resolvedOptionPath = if optionPath != null then optionPath else "seaweedfs";
    cfg = config.ojuny.${resolvedOptionPath};

    weedArgs = [
      "server"
      "-dir=${cfg.data_dir}"
      "-ip=${cfg.ip}"
      "-master.port=${toString cfg.master_port}"
      "-volume.port=${toString cfg.volume_port}"
      "-filer"
      "-filer.port=${toString cfg.filer_port}"
      "-s3"
      "-s3.port=${toString cfg.s3_port}"
    ]
    ++ lib.optional (cfg.s3_config_file != null) "-s3.config=${cfg.s3_config_file}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run SeaweedFS master, volume, filer and S3 services.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "seaweedfs";
        description = "Subdomain label for the filer UI. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the filer UI directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/seaweedfs";
        description = "SeaweedFS data directory.";
      };

      s3_port = lib.mkOption {
        type = lib.types.port;
        default = 8333;
        description = "SeaweedFS S3 API port.";
      };

      filer_port = lib.mkOption {
        type = lib.types.port;
        default = 8888;
        description = "SeaweedFS filer HTTP UI and API port.";
      };

      master_port = lib.mkOption {
        type = lib.types.port;
        default = 9333;
        description = "SeaweedFS master port.";
      };

      volume_port = lib.mkOption {
        type = lib.types.port;
        default = 8080;
        description = "SeaweedFS volume server port.";
      };

      ip = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Advertised IP address used by SeaweedFS components.";
      };

      s3_config_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional SeaweedFS S3 identity and credential JSON file.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.seaweedfs.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.seaweedfs = { };
      users.users.seaweedfs = {
        isSystemUser = true;
        group = "seaweedfs";
        home = cfg.data_dir;
        description = "SeaweedFS service user";
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 seaweedfs seaweedfs -"
      ];

      systemd.services.seaweedfs = {
        description = "SeaweedFS object storage";
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "simple";
          User = "seaweedfs";
          Group = "seaweedfs";
          WorkingDirectory = cfg.data_dir;
          ExecStart = "${lib.getExe pkgs.seaweedfs} ${lib.escapeShellArgs weedArgs}";
          Restart = "on-failure";
          RestartSec = 5;
          LimitNOFILE = 65536;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "SeaweedFS";
        description = "S3-compatible object storage and filer";
        port = cfg.filer_port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Storage";
      };
    };
  }
