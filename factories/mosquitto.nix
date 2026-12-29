{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "mosquitto: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "mosquitto";
    resolvedOptionPath = if optionPath != null then optionPath else "mosquitto";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared Mosquitto MQTT broker.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 1883;
        description = "MQTT TCP port.";
      };

      listen_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address the broker listens on.";
      };

      username = lib.mkOption {
        type = lib.types.str;
        default = "ojuny";
        description = "Broker username.";
      };

      password_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/mosquitto/password";
        description = "File containing the plain-text password for the broker user.";
      };

      generate_password = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the password file when it is missing.";
      };

      allow_anonymous = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow clients without a username and password.";
      };

      persistence = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Persist subscriptions and retained messages in the data directory.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/mosquitto";
        description = "Mosquitto data directory.";
      };

      acl = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "readwrite #" ];
        description = "Topic ACL entries for the broker user.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.mosquitto = {
        enable = true;
        dataDir = cfg.data_dir;
        persistence = cfg.persistence;
        listeners = [
          {
            port = cfg.port;
            address = cfg.listen_address;
            users.${cfg.username} = {
              passwordFile = cfg.password_file;
              acl = cfg.acl;
            };
            settings.allow_anonymous = cfg.allow_anonymous;
          }
        ];
      };

      systemd.services.ojuny-mosquitto-secrets = lib.mkIf cfg.generate_password {
        description = "Generate the Mosquitto broker password";
        wantedBy = [ "multi-user.target" ];
        before = [ "mosquitto.service" ];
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
          file=${lib.escapeShellArg cfg.password_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if [ ! -s "$file" ]; then
            openssl rand -hex 24 > "$file"
          fi
        '';
      };

      systemd.services.mosquitto = lib.mkIf cfg.generate_password {
        requires = [ "ojuny-mosquitto-secrets.service" ];
        wants = [ "ojuny-mosquitto-secrets.service" ];
        after = [ "ojuny-mosquitto-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Mosquitto";
        description = "Shared MQTT message broker";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
