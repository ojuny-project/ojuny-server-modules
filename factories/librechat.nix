{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "librechat: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "librechat";
    resolvedOptionPath = if optionPath != null then optionPath else "librechat";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    secretDir = "${cfg.data_dir}/secrets";
    credentials = {
      CREDS_KEY = "${secretDir}/creds-key";
      CREDS_IV = "${secretDir}/creds-iv";
      JWT_SECRET = "${secretDir}/jwt-secret";
      JWT_REFRESH_SECRET = "${secretDir}/jwt-refresh-secret";
    };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run LibreChat as the multi-provider AI chat interface.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3080;
        description = "LibreChat HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "librechat";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose LibreChat directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/librechat";
        description = "LibreChat data, uploads, logs, and secret directory.";
      };

      mongo_uri = lib.mkOption {
        type = lib.types.str;
        default = "mongodb://127.0.0.1:27017/librechat";
        description = "MongoDB connection URI for LibreChat.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow new users to register through the web interface.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      systemd.services.ojuny-librechat-secrets = lib.mkIf cfg.enable {
        description = "Generate LibreChat encryption and JWT secrets";
        wantedBy = [ "multi-user.target" ];
        before = [ "librechat.service" ];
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
          dir=${lib.escapeShellArg secretDir}
          install -d -m 0700 "$dir"

          write_secret() {
            file="$1"
            shift
            touch "$file"
            chmod 0600 "$file"
            if [ ! -s "$file" ]; then
              "$@" > "$file"
            fi
          }

          write_secret ${lib.escapeShellArg credentials.CREDS_KEY} openssl rand -hex 32
          write_secret ${lib.escapeShellArg credentials.CREDS_IV} openssl rand -hex 16
          write_secret ${lib.escapeShellArg credentials.JWT_SECRET} openssl rand -hex 32
          write_secret ${lib.escapeShellArg credentials.JWT_REFRESH_SECRET} openssl rand -hex 32
        '';
      };

      systemd.services.librechat = lib.mkIf cfg.enable {
        requires = [ "ojuny-librechat-secrets.service" ];
        after = [ "ojuny-librechat-secrets.service" ];
      };

      services.librechat = lib.mkIf cfg.enable {
        enable = true;
        dataDir = cfg.data_dir;
        enableLocalDB = false;
        meilisearch.enable = true;
        env = {
          HOST = bindAddress;
          PORT = cfg.port;
          MONGO_URI = cfg.mongo_uri;
          ALLOW_REGISTRATION = cfg.allow_registration;
        };
        inherit credentials;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "LibreChat";
        description = "Multi-provider AI chat interface";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "AI";
      };
    };
  }
