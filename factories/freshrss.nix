{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "freshrss: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "freshrss";
    resolvedOptionPath = if optionPath != null then optionPath else "freshrss";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serviceHost = if hasPublicHost then cfg.public_host else fqdn;
    serviceScheme = if hasPublicHost && config.ojuny.proxy.tls then "https" else "http";
    baseUrl = "${serviceScheme}://${serviceHost}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the FreshRSS RSS feed reader.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8094;
        description = "HTTP port for the FreshRSS web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "freshrss";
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
        description = "Expose FreshRSS directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/freshrss/data";
        description = "FreshRSS data directory.";
      };

      password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/freshrss/admin-password";
        description = "File containing the FreshRSS administrator password. Generated when missing.";
      };

      default_user = lib.mkOption {
        type = lib.types.str;
        default = "admin";
        description = "Default FreshRSS username.";
      };

      language = lib.mkOption {
        type = lib.types.str;
        default = "en";
        description = "Default FreshRSS language.";
      };

      api_enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable the FreshRSS Google Reader and Fever APIs.";
      };

      database_name = lib.mkOption {
        type = lib.types.str;
        default = "freshrss";
        description = "PostgreSQL database name.";
      };

      database_user = lib.mkOption {
        type = lib.types.str;
        default = "freshrss";
        description = "PostgreSQL role name. It must match the FreshRSS service user.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.database_user == "freshrss";
          message = "ojuny.${resolvedOptionPath}.database_user must be \"freshrss\" to match the local service user.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.postgresql = {
        enable = lib.mkDefault true;
        ensureDatabases = [ cfg.database_name ];
        ensureUsers = [
          {
            name = cfg.database_user;
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.tmpfiles.rules = [
        "d ${builtins.dirOf cfg.password_file} 0711 root root -"
        "d ${builtins.dirOf cfg.data_dir} 0711 root freshrss -"
      ];

      systemd.services.ojuny-freshrss-secrets = {
        description = "Generate the FreshRSS administrator password";
        wantedBy = [ "multi-user.target" ];
        before = [ "freshrss-config.service" ];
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
          file=${lib.escapeShellArg cfg.password_file}
          install -d -m 0711 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf '%s\n' "$(openssl rand -hex 24)" > "$file"
          fi
          chown freshrss:freshrss "$file"
          chmod 0400 "$file"
        '';
      };

      systemd.services.freshrss-config = {
        after = [
          "postgresql.target"
          "ojuny-freshrss-secrets.service"
        ];
        requires = [
          "postgresql.target"
          "ojuny-freshrss-secrets.service"
        ];
      };

      services.freshrss = {
        enable = true;
        baseUrl = baseUrl;
        defaultUser = cfg.default_user;
        passwordFile = cfg.password_file;
        language = cfg.language;
        dataDir = cfg.data_dir;
        webserver = "nginx";
        virtualHost = fqdn;
        authType = "form";
        api.enable = cfg.api_enable;
        database = {
          type = "pgsql";
          host = "/run/postgresql";
          port = null;
          user = cfg.database_user;
          passFile = null;
          name = cfg.database_name;
          tableprefix = null;
        };
      };

      services.nginx.virtualHosts.${fqdn}.listen = [
        {
          addr = bindAddress;
          port = cfg.port;
          ssl = false;
        }
      ];

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "FreshRSS";
        description = "RSS feed reader";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "News";
        health.path = "/i/";
      };
    };
  }
