{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "karakeep: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "karakeep";
    resolvedOptionPath = if optionPath != null then optionPath else "karakeep";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    databaseUrl = "postgresql://karakeep@localhost/karakeep?host=/run/postgresql";
    meiliMasterKeyFile = config.ojuny.meilisearch.master_key_file;
    settingsFile = "/var/lib/karakeep/settings.env";
    karakeepEnvironment = {
      DATABASE_URL = databaseUrl;
      HOST = bindAddress;
      PORT = toString cfg.port;
      DISABLE_NEW_RELEASE_CHECK = "true";
    };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Karakeep for bookmark hoarding and web archiving.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3001;
        description = "Karakeep web port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "karakeep";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Karakeep directly or through the reverse proxy.";
      };

      browser = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Run the headless browser for screenshots and page archiving.";
      };

      browser_port = lib.mkOption {
        type = lib.types.port;
        default = 9222;
        description = "Loopback port of the Karakeep headless browser.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = lib.optionals cfg.enable [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = !cfg.browser || cfg.browser_port != cfg.port;
          message = "ojuny.${resolvedOptionPath}.browser_port must differ from the web port.";
        }
      ];

      services.postgresql = lib.mkIf cfg.enable {
        ensureDatabases = [ "karakeep" ];
        ensureUsers = [
          {
            name = "karakeep";
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.services.ojuny-karakeep-secrets = lib.mkIf (cfg.enable && meiliMasterKeyFile != null) {
        description = "Prepare the Karakeep settings file with the shared Meilisearch key";
        wantedBy = [ "multi-user.target" ];
        before = [ "karakeep-init.service" ];
        after = [ "ojuny-meilisearch-secrets.service" ];
        path = [
          pkgs.coreutils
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
          dir="/var/lib/karakeep"
          file=${lib.escapeShellArg settingsFile}
          master_key_file=${lib.escapeShellArg (toString meiliMasterKeyFile)}
          install -d -m 0700 -o karakeep -g karakeep "$dir"
          touch "$file"
          chmod 0600 "$file"
          chown karakeep:karakeep "$file"
          nextauth_secret="$(sed -n 's/^NEXTAUTH_SECRET=//p' "$file" || true)"
          if [ -z "$nextauth_secret" ]; then
            nextauth_secret="$(openssl rand -base64 36)"
          fi
          tmp="$file.tmp"
          {
            printf 'MEILI_MASTER_KEY=%s\n' "$(cat "$master_key_file")"
            printf 'NEXTAUTH_SECRET=%s\n' "$nextauth_secret"
          } > "$tmp"
          chmod 0600 "$tmp"
          chown karakeep:karakeep "$tmp"
          mv "$tmp" "$file"
        '';
      };

      systemd.services.karakeep-init = lib.mkMerge [
        (lib.mkIf cfg.enable {
          environment.DATABASE_URL = databaseUrl;
        })
        (lib.mkIf (cfg.enable && meiliMasterKeyFile != null) {
          requires = [ "ojuny-karakeep-secrets.service" ];
          after = [ "ojuny-karakeep-secrets.service" ];
        })
      ];

      services.karakeep = lib.mkIf cfg.enable {
        enable = true;
        meilisearch.enable = true;
        extraEnvironment = karakeepEnvironment;
        browser = {
          enable = cfg.browser;
          port = cfg.browser_port;
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Karakeep";
        description = "Bookmark hoarding and web archiving";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Services";
      };
    };
  }
