{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "authelia: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "authelia";
    resolvedOptionPath = if optionPath != null then optionPath else "authelia";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    ldap = config.ojuny.ldap;
    redisServers = lib.filterAttrs (_: server: server.enable) config.services.redis.servers;
    redisPort =
      let
        enabled = lib.attrValues redisServers;
        first = if enabled == [ ] then null else lib.head enabled;
      in
      if first == null || first.port == 0 then 6379 else first.port;
    sessionDomain = if cfg.session_domain != null then cfg.session_domain else serviceDomain;
    jwtSecretFile = "${cfg.state_dir}/jwt-secret";
    storageEncryptionKeyFile = "${cfg.state_dir}/storage-encryption-key";
    sessionSecretFile = "${cfg.state_dir}/session-secret";
    ldapPasswordFile = "${cfg.state_dir}/ldap-password";
    notificationsFile = "${cfg.state_dir}/notifications.txt";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Authelia as an SSO and forward-auth portal.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9091;
        description = "Authelia HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "auth";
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
        description = "Expose Authelia directly or through the reverse proxy.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/authelia";
        description = "Directory holding Authelia secrets, SQLite storage, and notification files.";
      };

      theme = lib.mkOption {
        type = lib.types.enum [
          "light"
          "dark"
          "grey"
          "auto"
        ];
        default = "auto";
        description = "Authelia web UI theme.";
      };

      default_2fa_method = lib.mkOption {
        type = lib.types.enum [
          ""
          "totp"
          "webauthn"
          "mobile_push"
        ];
        default = "totp";
        description = "Default second factor method for new users.";
      };

      log_level = lib.mkOption {
        type = lib.types.enum [
          "trace"
          "debug"
          "info"
          "warn"
          "error"
        ];
        default = "info";
        description = "Authelia log verbosity.";
      };

      default_policy = lib.mkOption {
        type = lib.types.enum [
          "deny"
          "one_factor"
          "two_factor"
          "bypass"
        ];
        default = "one_factor";
        description = "Default access control policy for forward-auth protected resources.";
      };

      session_domain = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Cookie domain for Authelia sessions. Null uses <server-hostname>.<top-level-domain>.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Authelia with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = redisServers != { };
          message = "Authelia requires the shared Redis service to be enabled.";
        }
      ];

      systemd.services.ojuny-authelia-secrets = {
        description = "Generate Authelia secrets and LDAP bind password";
        wantedBy = [ "multi-user.target" ];
        before = [ "authelia-main.service" ];
        after = [
          "ojuny-ldap-secrets.service"
          "openldap.service"
        ];
        wants = [ "ojuny-ldap-secrets.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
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
          install -d -m 0755 "$(dirname "$dir")"
          install -d -m 0700 -o authelia-main -g authelia-main "$dir"

          write_secret() {
            file="$1"
            if [ ! -s "$file" ]; then
              printf '%s' "$(openssl rand -hex 32)" > "$file"
            fi
            chown authelia-main:authelia-main "$file"
            chmod 0400 "$file"
          }

          write_secret ${lib.escapeShellArg jwtSecretFile}
          write_secret ${lib.escapeShellArg storageEncryptionKeyFile}
          write_secret ${lib.escapeShellArg sessionSecretFile}

          ldap_source=${lib.escapeShellArg "${ldap.stateDir}/admin-password"}
          password=""
          if [ -s "$ldap_source" ]; then
            password="$(sed -n 's/^LDAP_ADMIN_PASSWORD=//p' "$ldap_source")"
            if [ -z "$password" ]; then
              password="$(cat "$ldap_source")"
            fi
          fi
          if [ -z "$password" ]; then
            echo "missing LDAP admin password; enable the base LDAP service first" >&2
            exit 1
          fi
          printf '%s' "$password" > ${lib.escapeShellArg ldapPasswordFile}
          chown authelia-main:authelia-main ${lib.escapeShellArg ldapPasswordFile}
          chmod 0400 ${lib.escapeShellArg ldapPasswordFile}

          touch ${lib.escapeShellArg notificationsFile}
          chown authelia-main:authelia-main ${lib.escapeShellArg notificationsFile}
          chmod 0600 ${lib.escapeShellArg notificationsFile}
        '';
      };

      systemd.services.authelia-main = {
        requires = [ "ojuny-authelia-secrets.service" ];
        after = [
          "ojuny-authelia-secrets.service"
          "openldap.service"
        ];
        wants = [ "openldap.service" ];
      };

      services.authelia.instances.main = {
        enable = true;
        secrets = {
          inherit
            jwtSecretFile
            storageEncryptionKeyFile
            sessionSecretFile
            ;
        };
        environmentVariables.AUTHELIA_AUTHENTICATION_BACKEND_LDAP_PASSWORD_FILE = ldapPasswordFile;
        settings = {
          theme = cfg.theme;
          default_2fa_method = cfg.default_2fa_method;
          server.address = "tcp://${bind}:${toString cfg.port}/";
          log.level = cfg.log_level;
          session = {
            domain = sessionDomain;
            storage = "cache";
            expiration = "1 hour";
            inactivity = "5 minutes";
            remember_me = "1 month";
          };
          cache.redis = {
            address = "tcp://127.0.0.1:${toString redisPort}";
            database = 0;
          };
          storage.local.path = "${cfg.state_dir}/db.sqlite3";
          notifier.filesystem.filename = notificationsFile;
          authentication_backend.ldap = {
            address = "ldap://127.0.0.1:${toString ldap.port}";
            implementation = "custom";
            base_dn = ldap.baseDn;
            additional_users_dn = "ou=people";
            users_filter = "(&(uid={input})(objectClass=inetOrgPerson))";
            additional_groups_dn = "ou=groups";
            groups_filter = "(&(memberUid={username})(objectClass=posixGroup))";
            user = "cn=admin,${ldap.baseDn}";
            attributes = {
              username = "uid";
              display_name = "cn";
              mail = "mail";
              group_name = "cn";
            };
          };
          access_control.default_policy = cfg.default_policy;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Authelia";
        description = "SSO and forward-auth portal";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Services";
        health.path = "/api/health";
      };
    };
  }
