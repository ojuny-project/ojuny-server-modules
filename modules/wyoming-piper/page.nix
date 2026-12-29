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
      # @option widget = "switch"; label = "Enable @name@"; group = "Piper"; description = "Run the Wyoming text-to-speech service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Wyoming port"; group = "Piper"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 10200;

      # @option widget = "text"; label = "Bind address"; group = "Piper"; advanced = true;
      ojuny.@optionPath@.bind_address = "127.0.0.1";

      # @option widget = "text"; label = "Voice"; group = "Piper"; description = "Piper voice model name or path.";
      ojuny.@optionPath@.voice = "en-us-ryan-medium";

      # @option widget = "spin"; label = "Speaker"; group = "Piper"; advanced = true; min = 0; max = 100;
      ojuny.@optionPath@.speaker = 0;

      # @option widget = "text"; label = "Noise scale"; group = "Piper"; advanced = true;
      ojuny.@optionPath@.noise_scale = 0.667;

      # @option widget = "text"; label = "Noise width"; group = "Piper"; advanced = true;
      ojuny.@optionPath@.noise_width = 0.333;

      # @option widget = "text"; label = "Length scale"; group = "Piper"; advanced = true;
      ojuny.@optionPath@.length_scale = 1.0;

      # @option widget = "switch"; label = "Use CUDA"; group = "Piper"; advanced = true; description = "Accelerate onnxruntime with CUDA.";
      ojuny.@optionPath@.use_cuda = false;

      # @option widget = "switch"; label = "Zeroconf discovery"; group = "Piper";
      ojuny.@optionPath@.zeroconf = true;

      # @option widget = "text"; label = "Zeroconf name"; group = "Piper"; advanced = true;
      ojuny.@optionPath@.zeroconf_name = "piper";

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "Piper"; advanced = true;
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
