{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "wyoming-piper: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "wyoming-piper";
    resolvedOptionPath = if optionPath != null then optionPath else "wyoming_piper";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Wyoming text-to-speech service backed by Piper.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 10200;
        description = "Wyoming protocol listener port.";
      };

      bind_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address the Wyoming server binds to.";
      };

      voice = lib.mkOption {
        type = lib.types.str;
        default = "en-us-ryan-medium";
        description = "Piper voice model name or path.";
      };

      speaker = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 0;
        description = "Speaker ID in a multi-speaker voice model.";
      };

      noise_scale = lib.mkOption {
        type = lib.types.float;
        default = 0.667;
        description = "Generator noise scale.";
      };

      noise_width = lib.mkOption {
        type = lib.types.float;
        default = 0.333;
        description = "Phoneme width noise.";
      };

      length_scale = lib.mkOption {
        type = lib.types.float;
        default = 1.0;
        description = "Phoneme length scale.";
      };

      use_cuda = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Accelerate onnxruntime with CUDA.";
      };

      zeroconf = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Advertise the service through Zeroconf discovery.";
      };

      zeroconf_name = lib.mkOption {
        type = lib.types.str;
        default = "piper";
        description = "Zeroconf advertised service name.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra arguments passed to wyoming-piper.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      services.wyoming.piper.servers.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        uri = "tcp://${cfg.bind_address}:${toString cfg.port}";
        voice = cfg.voice;
        speaker = cfg.speaker;
        noiseScale = cfg.noise_scale;
        noiseWidth = cfg.noise_width;
        lengthScale = cfg.length_scale;
        useCUDA = cfg.use_cuda;
        zeroconf = {
          enable = cfg.zeroconf;
          name = cfg.zeroconf_name;
        };
        extraArgs = cfg.extra_args;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Wyoming Piper";
        description = "Local text-to-speech service";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
