{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "netbird: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "netbird";
    resolvedOptionPath = if optionPath != null then optionPath else "netbird";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    secretDir = "/var/lib/ojuny/netbird";
    dataStoreKeyFile = "${secretDir}/datastore-key";
    turnPasswordFile = "${secretDir}/turn-password";
    turnSecretFile = "${secretDir}/turn-secret";
    oidcConfigEndpoint =
      if cfg.oidc_config_endpoint != "" then
        cfg.oidc_config_endpoint
      else
        "${cfg.oidc_issuer}/.well-known/openid-configuration";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the NetBird control server and optional client.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "netbird";
        description = "Subdomain label for the NetBird dashboard and APIs.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8090;
        description = "Loopback port for the assembled NetBird web endpoint.";
      };

      oidc_issuer = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "OIDC issuer URL, for example a Keycloak realm or Authelia client issuer.";
      };

      oidc_config_endpoint = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional OIDC discovery endpoint. Defaults to <oidc_issuer>/.well-known/openid-configuration.";
      };

      oidc_client_id = lib.mkOption {
        type = lib.types.str;
        default = "netbird";
        description = "OIDC client ID used by the NetBird dashboard and client.";
      };

      oidc_audience = lib.mkOption {
        type = lib.types.str;
        default = "netbird";
        description = "OIDC audience expected by NetBird.";
      };

      oidc_scopes = lib.mkOption {
        type = lib.types.str;
        default = "openid profile email";
        description = "Space-separated OIDC scopes requested by the dashboard.";
      };

      coturn_enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Run the bundled coturn TURN server for NetBird.";
      };

      turn_port = lib.mkOption {
        type = lib.types.port;
        default = 3478;
        description = "TURN listening port.";
      };

      client_enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run a NetBird client daemon on this host.";
      };

      client_port = lib.mkOption {
        type = lib.types.port;
        default = 51820;
        description = "WireGuard UDP port for the local NetBird client.";
      };

      client_interface = lib.mkOption {
        type = lib.types.str;
        default = "wt0";
        description = "WireGuard interface name for the local NetBird client.";
      };

      setup_key_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional NetBird setup key file for automated client login.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "NetBird requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.oidc_issuer != "";
          message = "ojuny.netbird.oidc_issuer must be set to your Keycloak or Authelia OIDC issuer URL.";
        }
      ];

      services.netbird.server = {
        enable = true;
        domain = fqdn;
        enableNginx = true;
        coturn = {
          enable = cfg.coturn_enable;
          passwordFile = turnPasswordFile;
        };
        management = {
          enable = true;
          enableNginx = true;
          oidcConfigEndpoint = oidcConfigEndpoint;
          settings = {
            DataStoreEncryptionKey = {
              _secret = dataStoreKeyFile;
            };
            TURNConfig = {
              Secret = {
                _secret = turnSecretFile;
              };
            };
          };
        };
        dashboard = {
          enable = true;
          enableNginx = true;
          settings = {
            AUTH_AUTHORITY = cfg.oidc_issuer;
            AUTH_CLIENT_ID = cfg.oidc_client_id;
            AUTH_AUDIENCE = cfg.oidc_audience;
            AUTH_SUPPORTED_SCOPES = cfg.oidc_scopes;
          };
        };
        signal = {
          enable = true;
          enableNginx = true;
        };
      };

      services.coturn.listening-port = lib.mkIf cfg.coturn_enable cfg.turn_port;

      services.nginx.virtualHosts.${fqdn}.listen = [
        {
          addr = "127.0.0.1";
          port = cfg.port;
          ssl = false;
        }
      ];

      services.netbird.clients.default = lib.mkIf cfg.client_enable {
        port = cfg.client_port;
        name = "netbird";
        interface = cfg.client_interface;
        hardened = false;
        autoStart = true;
        login.enable = cfg.setup_key_file != null;
        login.setupKeyFile = cfg.setup_key_file;
      };

      systemd.services.ojuny-netbird-secrets = {
        description = "Generate NetBird server secrets";
        wantedBy = [ "multi-user.target" ];
        before = [
          "netbird-management.service"
          "netbird-signal.service"
          "coturn.service"
        ];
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
          dir=${lib.escapeShellArg secretDir}
          install -d -m 0700 "$dir"
          write_secret() {
            file="$dir/$1"
            if [ ! -s "$file" ]; then
              openssl rand -hex "$2" > "$file"
            fi
            chmod 0600 "$file"
          }
          write_secret datastore-key 32
          write_secret turn-password 24
          write_secret turn-secret 32
        '';
      };

      systemd.services.netbird-management = {
        requires = [ "ojuny-netbird-secrets.service" ];
        after = [ "ojuny-netbird-secrets.service" ];
      };

      systemd.services.coturn = lib.mkIf cfg.coturn_enable {
        requires = [ "ojuny-netbird-secrets.service" ];
        after = [ "ojuny-netbird-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "NetBird";
        description = "Overlay network control server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = cfg.public_host == null;
        dashboard.category = "Network";
        health.path = "/";
      };
    };
  }
