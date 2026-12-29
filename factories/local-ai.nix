{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "local-ai: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "local-ai";
    resolvedOptionPath = if optionPath != null then optionPath else "local_ai";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run LocalAI as a local model inference API server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8088;
        description = "LocalAI HTTP API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "local-ai";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose LocalAI directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/local-ai";
        description = "LocalAI configuration and state directory.";
      };

      models_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/local-ai/models";
        description = "Directory containing LocalAI model files and model definitions.";
      };

      threads = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Number of inference threads.";
      };

      parallel_requests = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Number of parallel inference requests.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "error"
          "warn"
          "info"
          "debug"
          "trace"
        ];
        default = "warn";
        description = "LocalAI log level.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra command line arguments passed to LocalAI.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      users.groups."local-ai" = lib.mkIf cfg.enable { };

      users.users."local-ai" = lib.mkIf cfg.enable {
        isSystemUser = true;
        group = "local-ai";
        home = cfg.data_dir;
        description = "LocalAI service user";
      };

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${cfg.data_dir} 0750 local-ai local-ai -"
        "d ${cfg.models_dir} 0750 local-ai local-ai -"
      ];

      systemd.services.local-ai = lib.mkIf cfg.enable {
        description = "LocalAI local model inference server";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        environment = {
          LLAMACPP_PARALLEL = toString cfg.parallel_requests;
        };
        serviceConfig = {
          Type = "simple";
          User = "local-ai";
          Group = "local-ai";
          WorkingDirectory = cfg.data_dir;
          ExecStart = lib.escapeShellArgs (
            [
              "${pkgs.local-ai}/bin/local-ai"
              "--address=${bindAddress}:${toString cfg.port}"
              "--threads=${toString cfg.threads}"
              "--localai-config-dir=${cfg.data_dir}"
              "--models-path=${cfg.models_dir}"
              "--log-level=${cfg.log_level}"
            ]
            ++ lib.optional (cfg.parallel_requests > 1) "--parallel-requests"
            ++ cfg.extra_args
          );
          Restart = "on-failure";
          UMask = "0027";
          NoNewPrivileges = true;
          PrivateTmp = true;
          ProtectHome = true;
          ProtectSystem = "full";
          ReadWritePaths = [
            cfg.data_dir
            cfg.models_dir
          ];
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "LocalAI";
        description = "Local model inference API";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "AI";
      };
    };
  }
