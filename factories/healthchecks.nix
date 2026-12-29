{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "healthchecks: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "healthchecks";
    resolvedOptionPath = if optionPath != null then optionPath else "healthchecks";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else if cfg.expose == "proxy" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${fqdn}"
      else
        "http://${fqdn}:${toString cfg.port}";

    allowedHosts = [
      fqdn
      "localhost"
      "127.0.0.1"
    ]
    ++ lib.optional hasPublicHost cfg.public_host;
    secretServices = lib.optional cfg.generate_secret_key "ojuny-healthchecks-secrets.service";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Healthchecks cron and dead-man monitoring.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Healthchecks web port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "healthchecks";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with the public TLS certificate.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Healthchecks directly or through the reverse proxy.";
      };

      site_name = lib.mkOption {
        type = lib.types.str;
        default = "Healthchecks";
        description = "Site name shown in the web interface.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow visitors to create new accounts.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/healthchecks";
        description = "Healthchecks data directory for static assets and runtime files.";
      };

      secret_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/healthchecks/secret-key";
        description = "File containing the Django secret key.";
      };

      generate_secret_key = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the secret key file when it is missing.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.healthchecks.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      ojuny = {
        databases.postgresql.databases = lib.mkAfter [ "healthchecks" ];
      };

      systemd.tmpfiles.rules = lib.optional (cfg.data_dir != "/var/lib/healthchecks") (
        "d ${cfg.data_dir} 0750 healthchecks healthchecks -"
      );

      services.healthchecks = {
        enable = true;
        listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
        port = cfg.port;
        dataDir = cfg.data_dir;
        settings = {
          ALLOWED_HOSTS = allowedHosts;
          SECRET_KEY_FILE = cfg.secret_key_file;
          DEBUG = false;
          REGISTRATION_OPEN = cfg.allow_registration;
          DB = "postgres";
          DB_NAME = "healthchecks";
          DB_USER = "healthchecks";
          DB_HOST = "/run/postgresql";
          DB_PORT = toString config.services.postgresql.settings.port;
          SITE_NAME = cfg.site_name;
          SITE_ROOT = baseUrl;
          COMPRESS_ENABLED = "True";
        };
      };

      systemd.services.ojuny-healthchecks-secrets = lib.mkIf cfg.generate_secret_key {
        description = "Generate the Healthchecks secret key";
        wantedBy = [ "multi-user.target" ];
        before = [
          "healthchecks-migration.service"
          "healthchecks.service"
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
          file=${lib.escapeShellArg cfg.secret_key_file}
          dir="$(dirname "$file")"
          install -d -m 0750 -o healthchecks -g healthchecks "$dir"
          if [ ! -s "$file" ]; then
            (umask 0077; printf '%s' "$(openssl rand -hex 32)" > "$file")
          fi
          chown healthchecks:healthchecks "$file"
          chmod 0400 "$file"
        '';
      };

      systemd.services.healthchecks-migration = {
        requires = [ "postgresql.target" ] ++ secretServices;
        after = [ "postgresql.target" ] ++ secretServices;
      };

      systemd.services.healthchecks = {
        requires = [ "postgresql.target" ] ++ secretServices;
        after = [ "postgresql.target" ] ++ secretServices;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Healthchecks";
        description = "Cron and dead-man monitoring";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Monitoring";
        health.path = "/";
      };
    };
  }
