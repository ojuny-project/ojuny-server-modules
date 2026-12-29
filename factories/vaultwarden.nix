{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "vaultwarden: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "vaultwarden";
    resolvedOptionPath = if optionPath != null then optionPath else "vaultwarden";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl = if hasPublicHost then "https://${cfg.public_host}" else "http://${fqdn}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Bitwarden-compatible password vault.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8222;
        description = "Vaultwarden web listener port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "vaultwarden";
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
        description = "Expose Vaultwarden directly or through the reverse proxy.";
      };

      signups_allowed = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow new user accounts to register from the web vault.";
      };

      admin_token_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/vaultwarden/admin.env";
        description = "Environment file containing ADMIN_TOKEN for the admin page.";
      };

      generate_admin_token = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate a random ADMIN_TOKEN when the file does not contain one.";
      };

      use_postgresql = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Store the vault in the local PostgreSQL service instead of SQLite.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${builtins.dirOf cfg.admin_token_file} 0700 root root -"
      ];

      systemd.services.ojuny-vaultwarden-secrets = lib.mkIf (cfg.enable && cfg.generate_admin_token) {
        description = "Generate the Vaultwarden admin token";
        wantedBy = [ "multi-user.target" ];
        before = [ "vaultwarden.service" ];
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
          file=${lib.escapeShellArg cfg.admin_token_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^ADMIN_TOKEN=' "$file"; then
            printf 'ADMIN_TOKEN=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
        '';
      };

      services.vaultwarden = lib.mkIf cfg.enable {
        enable = true;
        dbBackend = if cfg.use_postgresql then "postgresql" else "sqlite_system";
        configurePostgres = cfg.use_postgresql;
        environmentFile = [ cfg.admin_token_file ];
        config = {
          DOMAIN = baseUrl;
          ROCKET_ADDRESS = bindAddress;
          ROCKET_PORT = cfg.port;
          SIGNUPS_ALLOWED = cfg.signups_allowed;
          ENABLE_WEBSOCKET = true;
        };
      };

      systemd.services.vaultwarden = lib.mkIf cfg.enable {
        requires = lib.optionals cfg.generate_admin_token [ "ojuny-vaultwarden-secrets.service" ];
        after = lib.optionals cfg.generate_admin_token [ "ojuny-vaultwarden-secrets.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Vaultwarden";
        description = "Bitwarden-compatible password vault";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Security";
        health.path = "/alive";
      };
    };
  }
