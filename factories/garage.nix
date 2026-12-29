{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "garage: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "garage";
    resolvedOptionPath = if optionPath != null then optionPath else "garage";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    bindAddress = if cfg.expose == "direct" then "0.0.0.0" else "127.0.0.1";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Garage S3-compatible object store.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3900;
        description = "S3 API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "garage";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "proxy"
          "direct"
        ];
        default = "local";
        description = "Expose the S3 API only locally, through the proxy, or directly.";
      };

      s3_region = lib.mkOption {
        type = lib.types.str;
        default = "garage";
        description = "S3 region returned to clients.";
      };

      rpc_port = lib.mkOption {
        type = lib.types.port;
        default = 3901;
        description = "Garage RPC port on loopback.";
      };

      admin_port = lib.mkOption {
        type = lib.types.port;
        default = 3903;
        description = "Garage admin API port on loopback.";
      };

      replication_factor = lib.mkOption {
        type = lib.types.ints.between 1 3;
        default = 1;
        description = "Garage replication factor.";
      };

      env_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/garage/garage.env";
        description = "Environment file containing the generated Garage RPC and admin secrets.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${builtins.dirOf cfg.env_file} 0700 root root -"
      ];

      systemd.services.ojuny-garage-secrets = {
        description = "Generate Garage RPC and admin secrets";
        wantedBy = [ "multi-user.target" ];
        before = [ "garage.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.env_file}
          install -d -m 0700 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf 'GARAGE_RPC_SECRET=%s\n' "$(openssl rand -hex 32)" > "$file"
            printf 'GARAGE_ADMIN_TOKEN=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
          chmod 0600 "$file"
        '';
      };

      services.garage = {
        enable = true;
        package = lib.mkDefault pkgs.garage_2;
        environmentFile = cfg.env_file;
        logLevel = "info";
        settings = {
          rpc_bind_addr = "127.0.0.1:${toString cfg.rpc_port}";
          rpc_public_addr = "127.0.0.1:${toString cfg.rpc_port}";
          replication_factor = cfg.replication_factor;
          s3_api = {
            s3_region = cfg.s3_region;
            api_bind_addr = "${bindAddress}:${toString cfg.port}";
          };
          admin.api_bind_addr = "127.0.0.1:${toString cfg.admin_port}";
        };
      };

      systemd.services.garage = {
        wants = [ "ojuny-garage-secrets.service" ];
        after = [ "ojuny-garage-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Garage";
        description = "S3-compatible object storage";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.enable = cfg.expose != "local";
        dashboard.category = "Storage";
        health.enable = false;
      };
    };
  }
