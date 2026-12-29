{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "wyoming-satellite: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "wyoming-satellite";
    resolvedOptionPath = if optionPath != null then optionPath else "wyoming_satellite";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Wyoming satellite endpoint.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 10700;
        description = "Wyoming protocol listener port.";
      };

      bind_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address the Wyoming satellite binds to.";
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = "satellite";
        description = "Satellite display name.";
      };

      area = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional Home Assistant area name.";
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = "wyoming-satellite";
        description = "System user the satellite runs as.";
      };

      group = lib.mkOption {
        type = lib.types.str;
        default = "wyoming-satellite";
        description = "System group the satellite runs as.";
      };

      microphone_command = lib.mkOption {
        type = lib.types.str;
        default = "arecord -r 16000 -c 1 -f S16_LE -t raw";
        description = "Command that captures raw microphone audio.";
      };

      microphone_auto_gain = lib.mkOption {
        type = lib.types.ints.between 0 31;
        default = 5;
        description = "Automatic gain control level in dBFS. Zero disables it.";
      };

      microphone_noise_suppression = lib.mkOption {
        type = lib.types.ints.between 0 4;
        default = 2;
        description = "Noise suppression level. Zero disables it.";
      };

      sound_command = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "aplay -r 22050 -c 1 -f S16_LE -t raw";
        description = "Command that plays raw sound output.";
      };

      awake_sound = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional WAV file played when a wake word is detected.";
      };

      done_sound = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional WAV file played when command recording ends.";
      };

      vad = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Only stream audio while speech is detected.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra arguments passed to wyoming-satellite.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      users.users.${cfg.user} = lib.mkIf (cfg.enable && cfg.user == "wyoming-satellite") {
        isSystemUser = true;
        group = cfg.group;
        extraGroups = [ "audio" ];
        home = "/var/lib/wyoming-satellite";
      };

      users.groups.${cfg.group} = lib.mkIf (cfg.enable && cfg.group == "wyoming-satellite") { };

      services.wyoming.satellite = lib.mkIf cfg.enable {
        enable = true;
        inherit (cfg) user group;
        uri = "tcp://${cfg.bind_address}:${toString cfg.port}";
        name = cfg.name;
        area = cfg.area;
        microphone = {
          command = cfg.microphone_command;
          autoGain = cfg.microphone_auto_gain;
          noiseSuppression = cfg.microphone_noise_suppression;
        };
        sound.command = cfg.sound_command;
        sounds = {
          awake = cfg.awake_sound;
          done = cfg.done_sound;
        };
        vad.enable = cfg.vad;
        extraArgs = cfg.extra_args;
      };

      systemd.services.wyoming-satellite = lib.mkIf cfg.enable {
        serviceConfig = {
          PrivateDevices = lib.mkForce false;
          DeviceAllow = lib.mkForce [ ];
          DevicePolicy = lib.mkForce "auto";
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Wyoming Satellite";
        description = "Voice satellite endpoint";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
