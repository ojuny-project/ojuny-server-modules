{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "wyoming-openwakeword: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "wyoming-openwakeword";
    resolvedOptionPath = if optionPath != null then optionPath else "wyoming_openwakeword";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Wyoming wake word detection service backed by OpenWakeWord.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 10400;
        description = "Wyoming protocol listener port.";
      };

      bind_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address the Wyoming server binds to.";
      };

      threshold = lib.mkOption {
        type = lib.types.float;
        default = 0.5;
        description = "Activation threshold between 0.0 and 1.0.";
      };

      trigger_level = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 1;
        description = "Number of activations before a wake word detection is registered.";
      };

      refractory_seconds = lib.mkOption {
        type = lib.types.either lib.types.int lib.types.float;
        default = 2;
        description = "Duration before a wake word can be detected again.";
      };

      custom_models_directories = lib.mkOption {
        type = lib.types.listOf lib.types.path;
        default = [ ];
        description = "Directories containing custom *.tflite wake word models.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra arguments passed to wyoming-openwakeword.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || (cfg.threshold >= 0.0 && cfg.threshold <= 1.0);
          message = "ojuny.${resolvedOptionPath}.threshold must be between 0.0 and 1.0.";
        }
      ];

      services.wyoming.openwakeword = lib.mkIf cfg.enable {
        enable = true;
        uri = "tcp://${cfg.bind_address}:${toString cfg.port}";
        threshold = cfg.threshold;
        triggerLevel = cfg.trigger_level;
        refractorySeconds = cfg.refractory_seconds;
        customModelsDirectories = cfg.custom_models_directories;
        extraArgs = cfg.extra_args;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Wyoming OpenWakeWord";
        description = "Local wake word detection service";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
