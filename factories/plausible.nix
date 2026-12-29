{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "plausible: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "plausible";
    resolvedOptionPath = if optionPath != null then optionPath else "plausible";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";

    postgresql = config.ojuny.postgresql or { };
    postgresqlPort = postgresql.port or 5432;
    clickhouse = config.ojuny.clickhouse or { };
    clickhousePort = clickhouse.port or 8123;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Plausible privacy-focused web analytics.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "plausible";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Loopback port used by the Plausible web server.";
      };

      secret_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/plausible/secret-key-base";
        description = "File containing the generated Phoenix secret key base.";
      };

      admin_email = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional administrator email seeded before the server starts listening.";
      };

      admin_name = lib.mkOption {
        type = lib.types.str;
        default = "Admin";
        description = "Display name for the seeded administrator.";
      };

      admin_password_hash_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional file containing a bcrypt hash for the seeded administrator.";
      };

      disable_registration = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Disallow public account registration.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "plausible";
        description = "PostgreSQL database name.";
      };

      mail_email = lib.mkOption {
        type = lib.types.str;
        default = "plausible@localhost";
        description = "Sender address for Plausible mail.";
      };

      smtp_host = lib.mkOption {
        type = lib.types.str;
        default = "localhost";
        description = "SMTP server host for outgoing mail.";
      };

      smtp_port = lib.mkOption {
        type = lib.types.port;
        default = 25;
        description = "SMTP server port for outgoing mail.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Plausible requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.admin_email == null || cfg.admin_password_hash_file != null;
          message = "Plausible admin_email requires admin_password_hash_file.";
        }
        {
          assertion = builtins.match "[A-Za-z0-9_]+" cfg.database_name != null;
          message = "Plausible database_name must contain only letters, digits and underscores.";
        }
      ];

      ojuny.postgresql.databases = lib.mkAfter [
        cfg.database_name
      ];

      systemd.tmpfiles.rules = [
        "d ${builtins.dirOf cfg.secret_key_file} 0700 root root -"
      ];

      systemd.services.ojuny-plausible-secrets = {
        description = "Generate the Plausible secret key base";
        wantedBy = [ "multi-user.target" ];
        before = [ "plausible.service" ];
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
          file=${lib.escapeShellArg cfg.secret_key_file}
          install -d -m 0700 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            openssl rand -hex 64 > "$file"
          fi
          chmod 0600 "$file"
        '';
      };

      systemd.services.ojuny-plausible-db = {
        description = "Ensure the Plausible PostgreSQL database extension";
        wantedBy = [ "multi-user.target" ];
        requires = [ "postgresql.service" ];
        after = [ "postgresql.service" ];
        path = [ config.services.postgresql.package ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = config.services.postgresql.superUser;
        };
        script = ''
          set -eu
          psql --port=${toString postgresqlPort} -d ${lib.escapeShellArg cfg.database_name} -tAc "CREATE EXTENSION IF NOT EXISTS citext;"
        '';
      };

      services.plausible = {
        enable = true;
        database.postgres = {
          setup = false;
          dbname = cfg.database_name;
          socket = "/run/postgresql";
        };
        database.clickhouse = {
          setup = true;
          url = "http://127.0.0.1:${toString clickhousePort}/default";
        };
        server = {
          disableRegistration = cfg.disable_registration;
          secretKeybaseFile = cfg.secret_key_file;
          listenAddress = "127.0.0.1";
          port = cfg.port;
          baseUrl = baseUrl;
        };
        adminUser = {
          email = cfg.admin_email;
          name = cfg.admin_name;
          passwordHashFile = cfg.admin_password_hash_file;
        };
        mail = {
          email = cfg.mail_email;
          smtp = {
            hostAddr = cfg.smtp_host;
            hostPort = cfg.smtp_port;
          };
        };
      };

      systemd.services.plausible = {
        requires = [
          "ojuny-plausible-secrets.service"
          "ojuny-plausible-db.service"
        ];
        after = [
          "ojuny-plausible-secrets.service"
          "ojuny-plausible-db.service"
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Plausible";
        description = "Privacy-focused web analytics";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Analytics";
        health.path = "/";
      };
    };
  }
