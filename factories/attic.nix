{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "attic: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "attic";
    resolvedOptionPath = if optionPath != null then optionPath else "attic";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    scheme = if cfg.public_host != null && config.ojuny.proxy.tls then "https" else "http";
    apiEndpoint =
      if cfg.public_host != null then "${scheme}://${cfg.public_host}/" else "http://${fqdn}/";
    allowedHosts =
      if cfg.allowed_hosts != [ ] then
        cfg.allowed_hosts
      else
        [ fqdn ] ++ lib.optional (cfg.public_host != null) cfg.public_host;
    storage =
      if cfg.storage_type == "local" then
        {
          type = "local";
          path = cfg.storage_path;
        }
      else
        {
          type = "s3";
          bucket = cfg.s3_bucket;
          region = cfg.s3_region;
        }
        // lib.optionalAttrs (cfg.s3_endpoint != null) {
          endpoint = cfg.s3_endpoint;
        };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Attic Nix binary cache server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
        description = "Attic HTTP listen port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "attic";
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
        description = "Expose Attic directly or through the reverse proxy.";
      };

      environment_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/attic/attic.env";
        description = "Environment file containing ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64 and optional S3 credentials.";
      };

      generate_secret = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the RS256 token secret in the environment file when it is missing.";
      };

      allowed_hosts = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Allowed Host headers. An empty list allows the internal FQDN and the public host.";
      };

      database_url = lib.mkOption {
        type = lib.types.str;
        default = "sqlite:///var/lib/atticd/server.db?mode=rwc";
        description = "Attic database URL. Use a PostgreSQL URL to share the PostgreSQL dependency.";
      };

      storage_type = lib.mkOption {
        type = lib.types.enum [
          "local"
          "s3"
        ];
        default = "local";
        description = "Attic chunk storage backend.";
      };

      storage_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/atticd/storage";
        description = "Local chunk storage directory when storage_type = \"local\".";
      };

      s3_bucket = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "S3 bucket name when storage_type = \"s3\".";
      };

      s3_region = lib.mkOption {
        type = lib.types.str;
        default = "us-east-1";
        description = "S3 region when storage_type = \"s3\".";
      };

      s3_endpoint = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional S3-compatible endpoint URL, for example http://127.0.0.1:9000.";
      };

      compression_type = lib.mkOption {
        type = lib.types.enum [
          "zstd"
          "brotli"
          "xz"
          "none"
        ];
        default = "zstd";
        description = "Chunk compression algorithm.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Attic with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.storage_type != "s3" || cfg.s3_bucket != "";
          message = "Attic with storage_type = \"s3\" requires s3_bucket to be set.";
        }
      ];

      services.atticd = {
        enable = true;
        environmentFile = cfg.environment_file;
        settings = {
          listen = "${bind}:${toString cfg.port}";
          "allowed-hosts" = allowedHosts;
          "api-endpoint" = apiEndpoint;
          database.url = cfg.database_url;
          inherit storage;
          compression.type = cfg.compression_type;
          "garbage-collection".interval = "12 hours";
        };
      };

      systemd.services.atticd = lib.mkIf cfg.generate_secret {
        requires = [ "ojuny-attic-secrets.service" ];
        after = [ "ojuny-attic-secrets.service" ];
      };

      systemd.services.ojuny-attic-secrets = lib.mkIf cfg.generate_secret {
        description = "Generate the Attic token signing secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "atticd.service" ];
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
          file=${lib.escapeShellArg cfg.environment_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=' "$file"; then
            printf 'ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=%s\n' \
              "$(${lib.getExe pkgs.openssl} genrsa -traditional 4096 | ${lib.getExe' pkgs.coreutils "base64"} -w0)" >> "$file"
          fi
        '';
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Attic";
        description = "Nix binary cache server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Build";
      };
    };
  }
