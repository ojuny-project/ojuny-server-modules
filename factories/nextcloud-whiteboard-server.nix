{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "nextcloud-whiteboard-server: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "nextcloud-whiteboard-server";
    resolvedOptionPath = if optionPath != null then optionPath else "nextcloud_whiteboard_server";
    cfg = config.ojuny.${resolvedOptionPath};
    nextcloud = config.ojuny.nextcloud;
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    nextcloudHost = "${nextcloud.host_name}.${serviceDomain}";
    hasPublicHost = nextcloud.public_host != null && nextcloud.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${nextcloud.public_host}"
      else
        "http://${nextcloudHost}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Nextcloud Whiteboard websocket backend.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3004;
        description = "Loopback port for the Whiteboard websocket backend.";
      };

      secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/nextcloud-whiteboard-server/jwt.env";
        description = "Environment file containing JWT_SECRET_KEY shared with the Nextcloud Whiteboard app.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = nextcloud.enable;
          message = "Nextcloud Whiteboard requires the Nextcloud service to be enabled.";
        }
        {
          assertion = config.ojuny.proxy.enable;
          message = "Nextcloud Whiteboard requires the reverse proxy to be enabled.";
        }
      ];

      services.nextcloud.extraApps = {
        whiteboard = config.services.nextcloud-whiteboard-server.package.passthru.app;
      };

      services.nextcloud-whiteboard-server = {
        enable = true;
        settings = {
          NEXTCLOUD_URL = baseUrl;
          PORT = toString cfg.port;
          HOST = "127.0.0.1";
        };
        secrets = [ cfg.secret_file ];
      };

      systemd.services.nextcloud-whiteboard-server = {
        requires = [ "ojuny-nextcloud-whiteboard-secrets.service" ];
        after = [ "ojuny-nextcloud-whiteboard-secrets.service" ];
        serviceConfig.EnvironmentFile = lib.mkForce [ cfg.secret_file ];
      };

      systemd.services.ojuny-nextcloud-whiteboard-secrets = {
        description = "Generate the Nextcloud Whiteboard JWT secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "nextcloud-whiteboard-server.service" ];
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
          file=${lib.escapeShellArg cfg.secret_file}
          install -d -m 0700 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf 'JWT_SECRET_KEY=%s\n' "$(openssl rand -hex 32)" > "$file"
          fi
          chmod 0600 "$file"
        '';
      };

      services.nginx.virtualHosts.${nextcloudHost}.locations."/whiteboard/" = {
        proxyPass = "http://127.0.0.1:${toString cfg.port}/";
        proxyWebsockets = true;
        recommendedProxySettings = lib.mkDefault true;
      };

      systemd.services.ojuny-nextcloud-whiteboard-config = {
        description = "Configure the Nextcloud Whiteboard backend URL and JWT secret";
        wantedBy = [ "multi-user.target" ];
        after = [
          "nextcloud-setup.service"
          "ojuny-nextcloud-whiteboard-secrets.service"
          "nextcloud-whiteboard-server.service"
        ];
        requires = [
          "nextcloud-setup.service"
          "ojuny-nextcloud-whiteboard-secrets.service"
        ];
        path = [ pkgs.coreutils ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          set -eu
          occ=${lib.escapeShellArg "${config.services.nextcloud.occ}/bin/nextcloud-occ"}
          secret="$(sed -n 's/^JWT_SECRET_KEY=//p' ${lib.escapeShellArg cfg.secret_file})"
          "$occ" config:app:set whiteboard collabBackendUrl --value=${lib.escapeShellArg "${baseUrl}/whiteboard"}
          "$occ" config:app:set whiteboard jwt_secret_key --type=string --value="$secret"
        '';
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Nextcloud Whiteboard";
        description = "Whiteboard websocket backend for Nextcloud";
        port = cfg.port;
        protocol = "http";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
