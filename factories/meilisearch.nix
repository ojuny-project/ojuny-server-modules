{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "meilisearch: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "meilisearch";
    resolvedOptionPath = if optionPath != null then optionPath else "meilisearch";
    cfg = config.ojuny.${resolvedOptionPath};
    generateKey = cfg.master_key_file != null && cfg.generate_master_key;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared Meilisearch search backend.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 7700;
        description = "Meilisearch HTTP API port.";
      };

      listen_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address Meilisearch listens on.";
      };

      environment = lib.mkOption {
        type = lib.types.enum [
          "production"
          "development"
        ];
        default = "production";
        description = "Meilisearch runtime environment.";
      };

      master_key_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "/var/lib/ojuny/meilisearch/master.key";
        description = "File containing the Meilisearch master key. Set to null to run without authentication.";
      };

      generate_master_key = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the master key file when it is missing.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.meilisearch = {
        enable = true;
        listenAddress = cfg.listen_address;
        listenPort = cfg.port;
        masterKeyFile = cfg.master_key_file;
        settings = {
          env = cfg.environment;
          no_analytics = true;
        };
      };

      systemd.services.ojuny-meilisearch-secrets = lib.mkIf generateKey {
        description = "Generate the Meilisearch master key";
        wantedBy = [ "multi-user.target" ];
        before = [ "meilisearch.service" ];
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
          file=${lib.escapeShellArg (toString cfg.master_key_file)}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if [ ! -s "$file" ]; then
            openssl rand -base64 36 > "$file"
          fi
        '';
      };

      systemd.services.meilisearch = lib.mkIf generateKey {
        requires = [ "ojuny-meilisearch-secrets.service" ];
        wants = [ "ojuny-meilisearch-secrets.service" ];
        after = [ "ojuny-meilisearch-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Meilisearch";
        description = "Shared full-text search backend";
        port = cfg.port;
        protocol = "http";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.path = "/health";
      };
    };
  }
