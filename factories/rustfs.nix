{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "rustfs: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "rustfs";
    resolvedOptionPath = if optionPath != null then optionPath else "rustfs";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run RustFS S3-compatible object storage.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "s3";
        description = "Subdomain label for the console. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      api_port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "S3 API port.";
      };

      console_port = lib.mkOption {
        type = lib.types.port;
        default = 9001;
        description = "RustFS web console port.";
      };

      listen_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address for the S3 API and console listeners.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/rustfs";
        description = "RustFS object storage data directory.";
      };

      region = lib.mkOption {
        type = lib.types.str;
        default = "us-east-1";
        description = "S3 region reported to clients.";
      };

      console_enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable the built-in RustFS web console.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "proxy"
        ];
        default = "proxy";
        description = "Keep the console local or expose it through the reverse proxy.";
      };

      environment_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/rustfs/credentials.env";
        description = "Environment file containing RUSTFS_ACCESS_KEY and RUSTFS_SECRET_KEY.";
      };

      generate_credentials = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate access and secret keys when the environment file is missing.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.services.ojuny-rustfs-secrets = lib.mkIf cfg.generate_credentials {
        description = "Generate RustFS access credentials";
        wantedBy = [ "multi-user.target" ];
        before = [ "rustfs.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.environment_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^RUSTFS_ACCESS_KEY=' "$file"; then
            printf 'RUSTFS_ACCESS_KEY=rustfs-%s\n' "$(openssl rand -hex 8)" >> "$file"
          fi
          if ! grep -q '^RUSTFS_SECRET_KEY=' "$file"; then
            printf 'RUSTFS_SECRET_KEY=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
        '';
      };

      services.rustfs = {
        enable = true;
        environmentFile = cfg.environment_file;
        settings = {
          RUSTFS_VOLUMES = cfg.data_dir;
          RUSTFS_ADDRESS = "${cfg.listen_address}:${toString cfg.api_port}";
          RUSTFS_CONSOLE_ADDRESS = "${cfg.listen_address}:${toString cfg.console_port}";
          RUSTFS_CONSOLE_ENABLE = lib.boolToString cfg.console_enable;
          RUSTFS_REGION = cfg.region;
        };
      };

      systemd.services.rustfs = lib.mkIf cfg.generate_credentials {
        requires = [ "ojuny-rustfs-secrets.service" ];
        after = [ "ojuny-rustfs-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "RustFS console";
        description = "S3-compatible object storage console";
        port = cfg.console_port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = if cfg.expose == "proxy" then cfg.public_host else null;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.enable = cfg.console_enable && cfg.expose != "local";
        dashboard.category = "Storage";
        health.path = "/";
        health.enable = cfg.console_enable && cfg.expose != "local";
      };

      ojuny.services."${resolvedName}-api" = {
        enable = true;
        displayName = "RustFS S3 API";
        description = "S3-compatible object storage API";
        port = cfg.api_port;
        protocol = "http";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
