# @server-module repo=@repo@ input=@input@ id=@id@ rev=@rev@ backendVersion=@backendVersion@

{ inputs, ... }:
{
  flake.modules.nixos.@moduleName@ = {
    imports = [
      (inputs.@input@.lib.@factory@ {
        name = "@name@";
        optionPath = "@optionRoot@";
        instance = @instance@;
      })
    ];

    config = {
      # @option widget = "switch"; label = "Enable @name@"; group = "Klipper"; description = "Run the Klipper 3D printer firmware host service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "MCU serial"; group = "Klipper"; description = "Serial device path for the printer controller board.";
      ojuny.@optionPath@.mcu_serial = "/dev/ttyUSB0";

      # @option widget = "spin"; label = "MCU baud rate"; group = "Klipper"; min = 1; advanced = true; description = "Serial baud rate for the printer controller board.";
      ojuny.@optionPath@.mcu_baud = 250000;

      # @option widget = "dropdown"; label = "Kinematics"; group = "Klipper"; choices = [ "cartesian" "corexy" "corexz" "delta" "polar" "rotary_delta" "winch" "limited_cartesian" "limited_corexy" "limited_corexz" "none" ]; description = "Klipper printer kinematics.";
      ojuny.@optionPath@.kinematics = "cartesian";

      # @option widget = "spin"; label = "Max velocity"; group = "Klipper"; min = 1; advanced = true; description = "Maximum printer velocity in millimeters per second.";
      ojuny.@optionPath@.max_velocity = 300;

      # @option widget = "spin"; label = "Max acceleration"; group = "Klipper"; min = 1; advanced = true; description = "Maximum printer acceleration in millimeters per second squared.";
      ojuny.@optionPath@.max_accel = 3000;

      # @option widget = "switch"; label = "Mutable config"; group = "Klipper"; description = "Keep the printer configuration editable outside the Nix store.";
      ojuny.@optionPath@.mutable_config = true;

      # @option widget = "text"; label = "Extra config"; group = "Klipper"; advanced = true; description = "Additional Klipper configuration sections such as steppers, heaters, and fans.";
      ojuny.@optionPath@.extra_config = "";
    };
  };
}
