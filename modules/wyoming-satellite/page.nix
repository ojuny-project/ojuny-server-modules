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
      # @option widget = "switch"; label = "Enable @name@"; group = "Wyoming satellite"; description = "Run the Wyoming satellite endpoint.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Wyoming port"; group = "Wyoming satellite"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 10700;

      # @option widget = "text"; label = "Bind address"; group = "Wyoming satellite"; advanced = true;
      ojuny.@optionPath@.bind_address = "127.0.0.1";

      # @option widget = "text"; label = "Satellite name"; group = "Wyoming satellite";
      ojuny.@optionPath@.name = "satellite";

      # @option widget = "text"; label = "Area"; group = "Wyoming satellite"; advanced = true; nullable = true;
      ojuny.@optionPath@.area = null;

      # @option widget = "text"; label = "System user"; group = "Wyoming satellite"; advanced = true;
      ojuny.@optionPath@.user = "wyoming-satellite";

      # @option widget = "text"; label = "System group"; group = "Wyoming satellite"; advanced = true;
      ojuny.@optionPath@.group = "wyoming-satellite";

      # @option widget = "text"; label = "Microphone command"; group = "Audio"; advanced = true;
      ojuny.@optionPath@.microphone_command = "arecord -r 16000 -c 1 -f S16_LE -t raw";

      # @option widget = "spin"; label = "Microphone auto gain"; group = "Audio"; advanced = true; min = 0; max = 31;
      ojuny.@optionPath@.microphone_auto_gain = 5;

      # @option widget = "spin"; label = "Noise suppression"; group = "Audio"; advanced = true; min = 0; max = 4;
      ojuny.@optionPath@.microphone_noise_suppression = 2;

      # @option widget = "text"; label = "Sound command"; group = "Audio"; advanced = true; nullable = true;
      ojuny.@optionPath@.sound_command = "aplay -r 22050 -c 1 -f S16_LE -t raw";

      # @option widget = "text"; label = "Awake sound"; group = "Audio"; advanced = true; nullable = true; description = "Optional WAV file played when a wake word is detected.";
      ojuny.@optionPath@.awake_sound = null;

      # @option widget = "text"; label = "Done sound"; group = "Audio"; advanced = true; nullable = true; description = "Optional WAV file played when command recording ends.";
      ojuny.@optionPath@.done_sound = null;

      # @option widget = "switch"; label = "Voice activity detection"; group = "Audio"; advanced = true; description = "Only stream audio while speech is detected.";
      ojuny.@optionPath@.vad = true;

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "Wyoming satellite"; advanced = true;
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
