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
      # @option widget = "switch"; label = "Enable @name@"; group = "Faster-Whisper"; description = "Run the Wyoming speech-to-text service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Wyoming port"; group = "Faster-Whisper"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 10300;

      # @option widget = "text"; label = "Bind address"; group = "Faster-Whisper"; advanced = true; description = "Address the Wyoming server binds to.";
      ojuny.@optionPath@.bind_address = "127.0.0.1";

      # @option widget = "text"; label = "Model"; group = "Faster-Whisper"; description = "Faster-Whisper model name or path.";
      ojuny.@optionPath@.model = "base-int8";

      # @option widget = "text"; label = "Language"; group = "Faster-Whisper"; description = "Language code or auto for automatic detection.";
      ojuny.@optionPath@.language = "en";

      # @option widget = "dropdown"; label = "Device"; group = "Faster-Whisper"; choices = [ "cpu" "cuda" "auto" ];
      ojuny.@optionPath@.device = "cpu";

      # @option widget = "dropdown"; label = "Task"; group = "Faster-Whisper"; choices = [ "transcribe" "translate" ];
      ojuny.@optionPath@.task = "transcribe";

      # @option widget = "dropdown"; label = "STT library"; group = "Faster-Whisper"; advanced = true; choices = [ "auto" "faster-whisper" "funasr" "onnx-asr" "qwen3-asr" "sherpa" "transformers" ];
      ojuny.@optionPath@.stt_library = "auto";

      # @option widget = "text"; label = "Initial prompt"; group = "Faster-Whisper"; advanced = true; nullable = true;
      ojuny.@optionPath@.initial_prompt = null;

      # @option widget = "spin"; label = "Beam size"; group = "Faster-Whisper"; advanced = true; min = 0; max = 10;
      ojuny.@optionPath@.beam_size = 0;

      # @option widget = "switch"; label = "Zeroconf discovery"; group = "Faster-Whisper"; description = "Advertise the service through Zeroconf discovery.";
      ojuny.@optionPath@.zeroconf = true;

      # @option widget = "text"; label = "Zeroconf name"; group = "Faster-Whisper"; advanced = true;
      ojuny.@optionPath@.zeroconf_name = "faster-whisper";

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "Faster-Whisper"; advanced = true;
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
