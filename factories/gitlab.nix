{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gitlab: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "gitlab";
    resolvedOptionPath = if optionPath != null then optionPath else "gitlab";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serviceHost = if hasPublicHost then cfg.public_host else fqdn;
    externalScheme = if hasPublicHost && config.ojuny.proxy.tls then "https" else "http";
    externalPort =
      if hasPublicHost then
        (if config.ojuny.proxy.tls then 443 else 80)
      else if cfg.expose == "direct" then
        cfg.port
      else
        80;
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    secretPath = name: "${cfg.secret_dir}/${name}";
    secretFile = secretPath "secret_key_base";
    dbFile = secretPath "db_key_base";
    otpFile = secretPath "otp_key_base";
    jwsFile = secretPath "openid_connect_signing_key";
    activeRecordPrimaryKeyFile = secretPath "active_record_primary_key";
    activeRecordDeterministicKeyFile = secretPath "active_record_deterministic_key";
    activeRecordSaltFile = secretPath "active_record_salt";
    initialRootPasswordFile = secretPath "initial_root_password";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the full GitLab server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8097;
        description = "Loopback HTTP port for the GitLab Nginx frontend.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "gitlab";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose GitLab directly or through the reverse proxy.";
      };

      state_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/gitlab/state";
        description = "GitLab state directory for repositories, uploads, builds and logs.";
      };

      secret_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/gitlab/secrets";
        description = "Directory for generated GitLab secrets and the initial root password.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "gitlab";
        description = "PostgreSQL database name.";
      };

      initial_root_email = lib.mkOption {
        type = lib.types.str;
        default = "admin@example.invalid";
        description = "Initial GitLab root email address.";
      };

      puma_workers = lib.mkOption {
        type = lib.types.ints.positive;
        default = 2;
        description = "Number of Puma worker processes.";
      };

      sidekiq_concurrency = lib.mkOption {
        type = lib.types.ints.positive;
        default = 1;
        description = "Sidekiq concurrency.";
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
        "d ${builtins.dirOf cfg.state_path} 0750 gitlab gitlab -"
        "d ${builtins.dirOf cfg.secret_dir} 0750 gitlab gitlab -"
        "d ${cfg.secret_dir} 0700 gitlab gitlab -"
      ];

      systemd.services.ojuny-gitlab-secrets = {
        description = "Generate GitLab secrets and initial root password";
        wantedBy = [ "multi-user.target" ];
        before = [
          "gitlab-config.service"
          "gitlab-db-config.service"
          "gitlab.service"
        ];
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
          dir=${lib.escapeShellArg cfg.secret_dir}
          install -d -m 0700 -o gitlab -g gitlab "$dir"

          generate_hex() {
            file="$1"
            bytes="$2"
            if [ ! -s "$file" ]; then
              openssl rand -hex "$bytes" > "$file"
            fi
          }

          generate_hex ${lib.escapeShellArg secretFile} 64
          generate_hex ${lib.escapeShellArg dbFile} 64
          generate_hex ${lib.escapeShellArg otpFile} 64
          generate_hex ${lib.escapeShellArg activeRecordPrimaryKeyFile} 16
          generate_hex ${lib.escapeShellArg activeRecordDeterministicKeyFile} 16
          generate_hex ${lib.escapeShellArg activeRecordSaltFile} 16
          generate_hex ${lib.escapeShellArg initialRootPasswordFile} 24

          if [ ! -s ${lib.escapeShellArg jwsFile} ]; then
            openssl genrsa 2048 > ${lib.escapeShellArg jwsFile}
          fi

          chown -R gitlab:gitlab "$dir"
          chmod 0700 "$dir"
          chmod 0600 "$dir"/*
        '';
      };

      systemd.services.gitlab-config = {
        after = [ "ojuny-gitlab-secrets.service" ];
        requires = [ "ojuny-gitlab-secrets.service" ];
      };

      systemd.services.gitlab-db-config = {
        after = [ "ojuny-gitlab-secrets.service" ];
        requires = [ "ojuny-gitlab-secrets.service" ];
      };

      services.gitlab = {
        enable = true;
        statePath = cfg.state_path;
        host = serviceHost;
        port = externalPort;
        https = externalScheme == "https";
        databaseCreateLocally = true;
        databaseName = cfg.database_name;
        databaseUsername = "gitlab";
        initialRootEmail = cfg.initial_root_email;
        initialRootPasswordFile = initialRootPasswordFile;
        secrets = {
          secretFile = secretFile;
          dbFile = dbFile;
          otpFile = otpFile;
          jwsFile = jwsFile;
          activeRecordPrimaryKeyFile = activeRecordPrimaryKeyFile;
          activeRecordDeterministicKeyFile = activeRecordDeterministicKeyFile;
          activeRecordSaltFile = activeRecordSaltFile;
        };
        puma.workers = cfg.puma_workers;
        sidekiq.concurrency = cfg.sidekiq_concurrency;
      };

      services.nginx = {
        enable = true;
        virtualHosts.${fqdn} = {
          listen = [
            {
              addr = bindAddress;
              port = cfg.port;
              ssl = false;
            }
          ];
          locations."/" = {
            proxyPass = "http://unix:/run/gitlab/gitlab-workhorse.socket";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_set_header Host $host;
              proxy_set_header X-Real-IP $remote_addr;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
              proxy_set_header X-Forwarded-Proto $scheme;
              client_max_body_size 0;
            '';
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "GitLab";
        description = "Git and DevOps platform";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Development";
        health.path = "/users/sign_in";
      };
    };
  }
