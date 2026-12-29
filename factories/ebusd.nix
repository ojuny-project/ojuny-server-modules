{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "ebusd: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "ebusd";
    resolvedOptionPath = if optionPath != null then optionPath else "ebusd";
    cfg = config.ojuny.${resolvedOptionPath};
    ebusdArgs = [
      "--device=${cfg.device}"
      "--port=${toString cfg.port}"
      "--configpath=${cfg.configpath}"
      "--scanconfig=${cfg.scanconfig}"
      "--foreground"
      "--updatecheck=off"
    ]
    ++ lib.optional cfg.readonly "--readonly"
    ++ lib.optionals cfg.mqtt.enable [
      "--mqtthost=${cfg.mqtt.host}"
      "--mqttport=${toString cfg.mqtt.port}"
    ]
    ++ lib.optionals (cfg.mqtt.enable && cfg.mqtt.retain) [ "--mqttretain" ]
    ++ lib.optionals (cfg.mqtt.enable && cfg.mqtt.home_assistant) [
      "--mqttint=${pkgs.ebusd}/etc/ebusd/mqtt-hassio.cfg"
      "--mqttjson"
    ];
    ebusdStart = pkgs.writeShellScript "ebusd-start" ''
      set -eu
      args=(
        ${lib.concatMapStringsSep "\n      " (arg: lib.escapeShellArg arg) ebusdArgs}
      )
      mqtt_username=${lib.escapeShellArg cfg.mqtt.username}
      if [ -n "$mqtt_username" ]; then
        args+=( "--mqttuser=$mqtt_username" )
      fi
      mqtt_password="''${EBUSD_MQTT_PASSWORD:-}"
      if [ -n "$mqtt_password" ]; then
        args+=( "--mqttpass=$mqtt_password" )
      fi
      exec ${pkgs.ebusd}/bin/ebusd "''${args[@]}"
    '';
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run ebusd for a local eBUS heating adapter.";
      };

      device = lib.mkOption {
        type = lib.types.str;
        default = "/dev/ttyUSB0";
        description = "eBUS device such as /dev/ttyUSB0 or a network adapter endpoint.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8888;
        description = "ebusd TCP and HTTP port.";
      };

      readonly = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Only read from the eBUS device and never write to it.";
      };

      configpath = lib.mkOption {
        type = lib.types.str;
        default = "https://ebus.github.io/";
        description = "Directory or URL for ebusd CSV configuration files.";
      };

      scanconfig = lib.mkOption {
        type = lib.types.str;
        default = "full";
        description = "Initial ebusd config scan mode.";
      };

      mqtt = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Publish eBUS values to MQTT.";
        };

        host = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
          description = "MQTT broker host.";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 1883;
          description = "MQTT broker port.";
        };

        username = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Optional MQTT username.";
        };

        password_file = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Optional environment file containing EBUSD_MQTT_PASSWORD for the MQTT broker.";
        };

        home_assistant = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Enable Home Assistant MQTT discovery topics.";
        };

        retain = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Set the retain flag on all MQTT topics.";
        };
      };
    };

    config = lib.mkIf cfg.enable {
      services.ebusd = {
        enable = true;
        device = cfg.device;
        port = cfg.port;
        readonly = cfg.readonly;
        configpath = cfg.configpath;
        scanconfig = cfg.scanconfig;
        mqtt.enable = false;
      };

      systemd.services.ebusd.serviceConfig = {
        ExecStart = lib.mkForce "${ebusdStart}";
        EnvironmentFile = lib.mkIf (
          cfg.mqtt.enable && cfg.mqtt.password_file != null
        ) cfg.mqtt.password_file;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "ebusd";
        description = "eBUS heating bus daemon";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
