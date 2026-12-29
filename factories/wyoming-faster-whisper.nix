{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "wyoming-faster-whisper: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "wyoming-faster-whisper";
    resolvedOptionPath = if optionPath != null then optionPath else "wyoming_faster_whisper";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Wyoming speech-to-text service backed by Faster-Whisper.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 10300;
        description = "Wyoming protocol listener port.";
      };

      bind_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address the Wyoming server binds to.";
      };

      model = lib.mkOption {
        type = lib.types.str;
        default = "base-int8";
        description = "Faster-Whisper model name or path.";
      };

      language = lib.mkOption {
        type = lib.types.str;
        default = "en";
        description = "Language code or auto for automatic detection.";
      };

      device = lib.mkOption {
        type = lib.types.enum [
          "cpu"
          "cuda"
          "auto"
        ];
        default = "cpu";
        description = "Inference device.";
      };

      task = lib.mkOption {
        type = lib.types.enum [
          "transcribe"
          "translate"
        ];
        default = "transcribe";
        description = "Whisper task.";
      };

      stt_library = lib.mkOption {
        type = lib.types.enum [
          "auto"
          "faster-whisper"
          "funasr"
          "onnx-asr"
          "qwen3-asr"
          "sherpa"
          "transformers"
        ];
        default = "auto";
        description = "Speech-to-text backend library.";
      };

      initial_prompt = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional initial prompt for transcription.";
      };

      beam_size = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 0;
        description = "Beam search width. Zero uses the upstream default.";
      };

      zeroconf = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Advertise the service through Zeroconf discovery.";
      };

      zeroconf_name = lib.mkOption {
        type = lib.types.str;
        default = "faster-whisper";
        description = "Zeroconf advertised service name.";
      };

      extra_args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Extra arguments passed to wyoming-faster-whisper.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      services.wyoming.faster-whisper.servers.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        uri = "tcp://${cfg.bind_address}:${toString cfg.port}";
        model = cfg.model;
        language = cfg.language;
        device = cfg.device;
        task = cfg.task;
        sttLibrary = cfg.stt_library;
        initialPrompt = cfg.initial_prompt;
        beamSize = cfg.beam_size;
        zeroconf = {
          enable = cfg.zeroconf;
          name = cfg.zeroconf_name;
        };
        extraArgs = cfg.extra_args;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Wyoming Faster-Whisper";
        description = "Local speech-to-text service";
        port = cfg.port;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
