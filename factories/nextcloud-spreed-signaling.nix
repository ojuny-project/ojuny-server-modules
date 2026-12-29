{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "nextcloud-spreed-signaling: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "nextcloud-spreed-signaling";
    resolvedOptionPath = if optionPath != null then optionPath else "nextcloud_spreed_signaling";
    cfg = config.ojuny.${resolvedOptionPath};
    nextcloud = config.ojuny.nextcloud;
    nextcloudApps = config.services.nextcloud.package.packages.apps;
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    nextcloudHost = "${nextcloud.host_name}.${serviceDomain}";
    signalHost = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = nextcloud.public_host != null && nextcloud.public_host != "";
    nextcloudUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${nextcloud.public_host}"
      else
        "http://${nextcloudHost}";
    hasSignalPublicHost = cfg.public_host != null && cfg.public_host != "";
    signalUrl =
      if hasSignalPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${signalHost}";
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    backendSecretFile = "${cfg.state_dir}/backend-secret";
    sessionHashKeyFile = "${cfg.state_dir}/session-hashkey";
    sessionBlockKeyFile = "${cfg.state_dir}/session-blockkey";
    internalSecretFile = "${cfg.state_dir}/internal-secret";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Nextcloud Talk standalone signaling server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8088;
        description = "Talk signaling HTTP and WebSocket port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "talk";
        description = "Subdomain label for the signaling server.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the signaling server directly or through the reverse proxy.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/nextcloud-spreed-signaling";
        description = "State directory for server configuration and generated secrets.";
      };

      turn_servers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "TURN server URLs such as turn:talk.example.com:3478?transport=udp.";
      };

      turn_apikey_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "File containing the TURN API key when TURN servers are configured.";
      };

      turn_secret_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "File containing the TURN shared secret when TURN servers are configured.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = nextcloud.enable;
          message = "Nextcloud Talk signaling requires the Nextcloud service to be enabled.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.nextcloud_spreed_signaling.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion =
            cfg.turn_servers == [ ] || (cfg.turn_apikey_file != null && cfg.turn_secret_file != null);
          message = "Nextcloud Talk signaling with TURN servers requires turn_apikey_file and turn_secret_file.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.nextcloud.extraApps = lib.mkIf (nextcloudApps ? spreed) {
        inherit (nextcloudApps) spreed;
      };

      services.nextcloud-spreed-signaling = {
        enable = true;
        stateDir = cfg.state_dir;
        hostName = signalHost;
        configureNginx = false;
        backends.nextcloud = {
          urls = [ nextcloudUrl ];
          secretFile = backendSecretFile;
        };
        settings = {
          http.listen = "${listenAddress}:${toString cfg.port}";
          sessions.hashkeyFile = sessionHashKeyFile;
          sessions.blockkeyFile = sessionBlockKeyFile;
          clients.internalsecretFile = internalSecretFile;
          turn.servers = cfg.turn_servers;
          turn.apikeyFile = cfg.turn_apikey_file;
          turn.secretFile = cfg.turn_secret_file;
        };
      };

      systemd.services.ojuny-nextcloud-spreed-secrets = {
        description = "Generate Nextcloud Talk signaling secrets";
        wantedBy = [ "multi-user.target" ];
        before = [ "nextcloud-spreed-signaling.service" ];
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
          dir=${lib.escapeShellArg cfg.state_dir}
          user=${lib.escapeShellArg config.services.nextcloud-spreed-signaling.user}
          group=${lib.escapeShellArg config.services.nextcloud-spreed-signaling.group}
          install -d -m 0750 -o "$user" -g "$group" "$dir"
          write_secret() {
            file="$dir/$1"
            if [ ! -s "$file" ]; then
              openssl rand -hex "$2" | tr -d '\n' > "$file"
            fi
            chown "$user:$group" "$file"
            chmod 0600 "$file"
          }
          write_secret backend-secret 32
          write_secret session-hashkey 32
          write_secret session-blockkey 16
          write_secret internal-secret 32
        '';
      };

      systemd.services.nextcloud-spreed-signaling = {
        requires = [ "ojuny-nextcloud-spreed-secrets.service" ];
        after = [ "ojuny-nextcloud-spreed-secrets.service" ];
      };

      systemd.services.ojuny-nextcloud-talk = {
        description = "Register the Nextcloud Talk high-performance backend";
        wantedBy = [ "multi-user.target" ];
        after = [
          "nextcloud-setup.service"
          "nextcloud-spreed-signaling.service"
          "ojuny-nextcloud-spreed-secrets.service"
        ];
        requires = [
          "nextcloud-setup.service"
          "ojuny-nextcloud-spreed-secrets.service"
        ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          set -eu
          occ=${lib.escapeShellArg "${config.services.nextcloud.occ}/bin/nextcloud-occ"}
          url=${lib.escapeShellArg signalUrl}
          secret="$(cat ${lib.escapeShellArg backendSecretFile})"
          if ! "$occ" talk:signaling:list 2>/dev/null | grep -F "$url" >/dev/null 2>&1; then
            "$occ" talk:signaling:add "$url" "$secret"
          fi
        '';
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Nextcloud Talk signaling";
        description = "Standalone signaling backend for Nextcloud Talk";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/api/v1/welcome";
      };
    };
  }
