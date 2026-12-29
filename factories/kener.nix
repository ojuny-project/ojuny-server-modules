{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "kener: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "kener";
    resolvedOptionPath = if optionPath != null then optionPath else "kener";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Kener as a status page and uptime monitor.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3003;
        description = "Kener HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "kener";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Kener directly or through the reverse proxy.";
      };

      redis_host = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Shared Redis host.";
      };

      redis_port = lib.mkOption {
        type = lib.types.port;
        default = 6379;
        description = "Shared Redis port.";
      };

      environment_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/kener/kener.env";
        description = "Environment file containing KENER_SECRET_KEY.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      systemd.services.ojuny-kener-secrets = lib.mkIf cfg.enable {
        description = "Generate the Kener secret key";
        wantedBy = [ "multi-user.target" ];
        before = [ "kener.service" ];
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
          if ! grep -q '^KENER_SECRET_KEY=' "$file"; then
            printf 'KENER_SECRET_KEY=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
        '';
      };

      systemd.services.kener = lib.mkIf cfg.enable {
        requires = [ "ojuny-kener-secrets.service" ];
        after = [ "ojuny-kener-secrets.service" ];
      };

      services.kener = lib.mkIf cfg.enable {
        enable = true;
        environmentFile = cfg.environment_file;
        redis = {
          createLocally = false;
          host = cfg.redis_host;
          port = cfg.redis_port;
        };
        settings = {
          HOST = bindAddress;
          PORT = toString cfg.port;
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Kener";
        description = "Status page and uptime monitor";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Monitoring";
      };
    };
  }
