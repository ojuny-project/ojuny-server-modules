{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "paperless: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "paperless";
    resolvedOptionPath = if optionPath != null then optionPath else "paperless";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
    scheme = if hasPublicHost then (if config.ojuny.proxy.tls then "https" else "http") else "http";
    allowedHosts = lib.concatStringsSep "," (
      [
        fqdn
        "localhost"
        "127.0.0.1"
      ]
      ++ lib.optional hasPublicHost cfg.public_host
    );
    allowedOrigins = lib.concatStringsSep "," (
      [
        "http://${fqdn}"
        "http://localhost"
        "http://127.0.0.1"
      ]
      ++ lib.optional hasPublicHost "${scheme}://${cfg.public_host}"
    );

    redis = config.ojuny.redis or { };
    redisPort = redis.port or 6379;
    gotenberg = config.ojuny.gotenberg or { };
    gotenbergEnabled = gotenberg.enable or false;
    gotenbergPort = gotenberg.port or 3001;
    tika = config.ojuny.tika or { };
    tikaEnabled = tika.enable or false;
    tikaPort = tika.port or 9998;

    paperlessServices = [
      "paperless-scheduler"
      "paperless-task-queue"
      "paperless-consumer"
      "paperless-web"
    ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Paperless-ngx document ingestion, OCR, and search.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "paperless";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 28981;
        description = "Loopback port used by Paperless-ngx.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/paperless";
        description = "Paperless data directory.";
      };

      media_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/paperless/media";
        description = "Directory for stored document media.";
      };

      consumption_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/paperless/consume";
        description = "Directory watched for new documents to ingest.";
      };

      admin_password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/paperless/admin-password";
        description = "File containing the generated Paperless superuser password.";
      };

      ocr_language = lib.mkOption {
        type = lib.types.str;
        default = "eng";
        description = "Tesseract OCR language selection, for example eng+deu.";
      };

      enable_tika = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Use Gotenberg and Tika for Office and e-mail conversion when those modules are enabled.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Paperless requires the reverse proxy to be enabled.";
        }
      ];

      ojuny.postgresql.databases = lib.mkAfter [
        "paperless"
      ];

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 paperless paperless -"
        "d ${cfg.media_dir} 0750 paperless paperless -"
        "d ${cfg.consumption_dir} 0750 paperless paperless -"
      ];

      services.paperless = {
        enable = true;
        address = "127.0.0.1";
        port = cfg.port;
        dataDir = cfg.data_dir;
        mediaDir = cfg.media_dir;
        consumptionDir = cfg.consumption_dir;
        passwordFile = cfg.admin_password_file;
        database.createLocally = false;
        settings = lib.mkMerge [
          {
            PAPERLESS_URL = baseUrl;
            PAPERLESS_ALLOWED_HOSTS = allowedHosts;
            PAPERLESS_CSRF_TRUSTED_ORIGINS = allowedOrigins;
            PAPERLESS_CORS_ALLOWED_HOSTS = allowedOrigins;
            PAPERLESS_DBENGINE = "postgresql";
            PAPERLESS_DBHOST = "/run/postgresql";
            PAPERLESS_DBNAME = "paperless";
            PAPERLESS_DBUSER = "paperless";
            PAPERLESS_REDIS = "redis://127.0.0.1:${toString redisPort}/0";
            PAPERLESS_OCR_LANGUAGE = cfg.ocr_language;
          }
          (lib.optionalAttrs (cfg.enable_tika && gotenbergEnabled) {
            PAPERLESS_GOTENBERG_ENABLED = true;
            PAPERLESS_TIKA_GOTENBERG_ENDPOINT = "http://127.0.0.1:${toString gotenbergPort}";
          })
          (lib.optionalAttrs (cfg.enable_tika && tikaEnabled) {
            PAPERLESS_TIKA_ENABLED = true;
            PAPERLESS_TIKA_ENDPOINT = "http://127.0.0.1:${toString tikaPort}";
          })
        ];
      };

      systemd.services = {
        ojuny-paperless-secrets = {
          description = "Generate the Paperless superuser password";
          wantedBy = [ "multi-user.target" ];
          before = paperlessServices;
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
            file=${lib.escapeShellArg cfg.admin_password_file}
            install -d -m 0700 "$(dirname "$file")"
            if [ ! -s "$file" ]; then
              openssl rand -hex 24 > "$file"
            fi
            chmod 0600 "$file"
          '';
        };
      }
      // lib.genAttrs paperlessServices (_: {
        requires = [ "ojuny-paperless-secrets.service" ];
        after = [ "ojuny-paperless-secrets.service" ];
      });

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Paperless-ngx";
        description = "Document ingestion, OCR and search";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Services";
        health.path = "/";
      };
    };
  }
