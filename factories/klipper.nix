{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "klipper: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "klipper";
    resolvedOptionPath = if optionPath != null then optionPath else "klipper";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Klipper 3D printer firmware host service.";
      };

      mcu_serial = lib.mkOption {
        type = lib.types.str;
        default = "/dev/ttyUSB0";
        description = "Serial device path for the printer controller board.";
      };

      mcu_baud = lib.mkOption {
        type = lib.types.int;
        default = 250000;
        description = "Serial baud rate for the printer controller board.";
      };

      kinematics = lib.mkOption {
        type = lib.types.enum [
          "cartesian"
          "corexy"
          "corexz"
          "delta"
          "polar"
          "rotary_delta"
          "winch"
          "limited_cartesian"
          "limited_corexy"
          "limited_corexz"
          "none"
        ];
        default = "cartesian";
        description = "Klipper printer kinematics.";
      };

      max_velocity = lib.mkOption {
        type = lib.types.int;
        default = 300;
        description = "Maximum printer velocity in millimeters per second.";
      };

      max_accel = lib.mkOption {
        type = lib.types.int;
        default = 3000;
        description = "Maximum printer acceleration in millimeters per second squared.";
      };

      mutable_config = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Keep the printer configuration editable outside the Nix store.";
      };

      extra_config = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Additional Klipper configuration sections such as steppers, heaters, and fans.";
      };
    };

    config = {
      services.klipper = lib.mkIf cfg.enable {
        enable = true;
        logFile = "/var/lib/klipper/klipper.log";
        mutableConfig = cfg.mutable_config;
        settings = {
          mcu = {
            serial = cfg.mcu_serial;
            baud = cfg.mcu_baud;
          };
          printer = {
            kinematics = cfg.kinematics;
            max_velocity = cfg.max_velocity;
            max_accel = cfg.max_accel;
          };
        };
        extraSettings = cfg.extra_config;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Klipper";
        description = "3D printer firmware host";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
