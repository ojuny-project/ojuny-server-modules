{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "deye-dummycloud: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "deye-dummycloud";
    resolvedOptionPath = if optionPath != null then optionPath else "deye_dummycloud";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the local Deye solar inverter cloud emulator.";
      };

      mqtt_broker_url = lib.mkOption {
        type = lib.types.str;
        default = "mqtt://127.0.0.1:1883";
        description = "MQTT broker URL used to publish inverter telemetry.";
      };

      mqtt_username = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional MQTT username.";
      };

      mqtt_password_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file containing MQTT_PASSWORD for the MQTT broker.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.deye-dummycloud = {
        enable = true;
        mqttBrokerUrl = cfg.mqtt_broker_url;
        mqttUsername = cfg.mqtt_username;
        mqttPassword = "";
      };

      systemd.services.deye-dummycloud.serviceConfig.EnvironmentFile = lib.mkIf (
        cfg.mqtt_password_file != null
      ) cfg.mqtt_password_file;

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Deye Dummycloud";
        description = "Deye solar inverter cloud emulator";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
