{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "bitwarden-official: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "bitwarden-official";
    resolvedOptionPath = if optionPath != null then optionPath else "bitwarden_official";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    envelopeFile = "${cfg.state_dir}/bitwarden.env";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the official Bitwarden Lite self-hosted stack.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8087;
        description = "Host port for the Bitwarden web vault and API.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "bitwarden";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Public FQDN served by the reverse proxy with TLS. Bitwarden clients require HTTPS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose Bitwarden directly or through the reverse proxy.";
      };

      image = lib.mkOption {
        type = lib.types.str;
        default = "ghcr.io/bitwarden/lite:latest";
        description = "Official Bitwarden Lite container image. Pin a tag for reproducibility.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/bitwarden";
        description = "Directory holding Bitwarden configuration, logs and generated database password.";
      };

      installation_id = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Installation ID from https://bitwarden.com/host/.";
      };

      installation_key = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Installation key from https://bitwarden.com/host/.";
      };

      enable_admin = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable the Bitwarden admin portal.";
      };

      enable_events = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable the Bitwarden events service.";
      };

      enable_icons = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable website icon fetching.";
      };

      enable_sso = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable the Bitwarden SSO service.";
      };

      disable_user_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Prevent new users from registering on this Bitwarden instance.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Bitwarden with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.public_host != null;
          message = "Bitwarden requires public_host to be set so clients reach it over HTTPS through the reverse proxy.";
        }
        {
          assertion = config.services.postgresql.enable;
          message = "Bitwarden requires the shared PostgreSQL service to be enabled.";
        }
        {
          assertion = cfg.installation_id != "" && cfg.installation_key != "";
          message = "Bitwarden requires installation_id and installation_key from https://bitwarden.com/host/.";
        }
      ];

      services.postgresql.ensureDatabases = lib.mkAfter [ "bitwarden" ];
      services.postgresql.ensureUsers = lib.mkAfter [
        {
          name = "bitwarden";
          ensureDBOwnership = true;
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${cfg.state_dir} 0700 postgres postgres -"
        "d ${cfg.state_dir}/config 0755 root root -"
        "d ${cfg.state_dir}/logs 0755 root root -"
      ];

      systemd.services.ojuny-bitwarden-secrets = {
        description = "Generate the Bitwarden database password and environment file";
        wantedBy = [ "multi-user.target" ];
        requires = [ "postgresql.service" ];
        after = [
          "postgresql.service"
          "systemd-tmpfiles-setup.service"
        ];
        before = [ "docker-bitwarden.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
          config.services.postgresql.package
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = "postgres";
          Group = "postgres";
          UMask = "0077";
        };
        script = ''
          set -eu
          dir=${lib.escapeShellArg cfg.state_dir}
          install -d -m 0700 "$dir"
          password_file="$dir/db-password"
          if [ ! -s "$password_file" ]; then
            printf '%s' "$(openssl rand -hex 24)" > "$password_file"
          fi
          password="$(cat "$password_file")"
          printf 'BW_DB_PASSWORD=%s\n' "$password" > ${lib.escapeShellArg envelopeFile}
          chmod 0600 "$password_file" ${lib.escapeShellArg envelopeFile}
          psql -d postgres -v ON_ERROR_STOP=1 -v pw="$password" <<'SQL'
          ALTER ROLE bitwarden WITH LOGIN PASSWORD :'pw';
          SQL
        '';
      };

      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      virtualisation.oci-containers.containers.bitwarden = {
        image = cfg.image;
        extraOptions = [ "--network=host" ];
        environmentFiles = [ envelopeFile ];
        volumes = [
          "${cfg.state_dir}/config:/etc/bitwarden"
          "${cfg.state_dir}/logs:/var/log/bitwarden"
        ];
        environment = {
          BW_DOMAIN = if cfg.public_host != null then cfg.public_host else fqdn;
          BW_DB_PROVIDER = "postgresql";
          BW_DB_SERVER = "127.0.0.1";
          BW_DB_PORT = "5432";
          BW_DB_DATABASE = "bitwarden";
          BW_DB_USERNAME = "bitwarden";
          BW_INSTALLATION_ID = cfg.installation_id;
          BW_INSTALLATION_KEY = cfg.installation_key;
          BW_PORT_HTTP = toString cfg.port;
          BW_ENABLE_SSL = "false";
          BW_ENABLE_IPV6 = "false";
          BW_ENABLE_ADMIN = lib.boolToString cfg.enable_admin;
          BW_ENABLE_EVENTS = lib.boolToString cfg.enable_events;
          BW_ENABLE_ICONS = lib.boolToString cfg.enable_icons;
          BW_ENABLE_SSO = lib.boolToString cfg.enable_sso;
          globalSettings__disableUserRegistration = lib.boolToString cfg.disable_user_registration;
          BACKUP_DB = "0";
        };
      };

      systemd.services.docker-bitwarden = {
        requires = [ "ojuny-bitwarden-secrets.service" ];
        after = [ "ojuny-bitwarden-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Bitwarden";
        description = "Official Bitwarden password manager stack";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Security";
      };
    };
  }
