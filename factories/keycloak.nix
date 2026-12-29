{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "keycloak: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "keycloak";
    resolvedOptionPath = if optionPath != null then optionPath else "keycloak";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "::";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    internalHost = "${cfg.host_name}.${serviceDomain}";
    publicHost = cfg.public_host != null && cfg.public_host != "";
    hostname = if publicHost then cfg.public_host else internalHost;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Keycloak as the identity and access management server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
        description = "Keycloak HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "keycloak";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN used to build issuer URLs.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Keycloak directly or through the reverse proxy.";
      };

      admin_password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/keycloak/admin.env";
        description = "Environment file containing KC_BOOTSTRAP_ADMIN_PASSWORD.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      services.postgresql = lib.mkIf cfg.enable {
        ensureDatabases = [ "keycloak" ];
        ensureUsers = [
          {
            name = "keycloak";
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.services.ojuny-keycloak-secrets = lib.mkIf cfg.enable {
        description = "Generate the Keycloak bootstrap administrator password";
        wantedBy = [ "multi-user.target" ];
        before = [ "keycloak.service" ];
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
          file=${lib.escapeShellArg cfg.admin_password_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^KC_BOOTSTRAP_ADMIN_PASSWORD=' "$file"; then
            printf 'KC_BOOTSTRAP_ADMIN_PASSWORD=%s\n' "$(openssl rand -hex 24)" >> "$file"
          fi
        '';
      };

      systemd.services.keycloak = lib.mkIf cfg.enable {
        requires = [ "ojuny-keycloak-secrets.service" ];
        after = [ "ojuny-keycloak-secrets.service" ];
        environment = {
          KC_BOOTSTRAP_ADMIN_USERNAME = "admin";
        };
        serviceConfig.EnvironmentFile = [ cfg.admin_password_file ];
      };

      services.keycloak = lib.mkIf cfg.enable {
        enable = true;
        initialAdminPassword = null;
        database = {
          type = "postgresql";
          createLocally = false;
          host = "/run/postgresql";
          port = 5432;
          name = "keycloak";
          username = "keycloak";
        };
        settings = {
          hostname = hostname;
          http-host = bindAddress;
          http-port = cfg.port;
          http-enabled = true;
          proxy-headers = if cfg.expose == "proxy" then "xforwarded" else "none";
          hostname-backchannel-dynamic = cfg.expose == "proxy";
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Keycloak";
        description = "Identity and access management";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Services";
        health.path = "/realms/master/.well-known/openid-configuration";
      };
    };
  }
