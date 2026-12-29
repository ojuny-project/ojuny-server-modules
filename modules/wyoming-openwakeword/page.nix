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
      # @option widget = "switch"; label = "Enable @name@"; group = "OpenWakeWord"; description = "Run the Wyoming wake word detection service.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Wyoming port"; group = "OpenWakeWord"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 10400;

      # @option widget = "text"; label = "Bind address"; group = "OpenWakeWord"; advanced = true;
      ojuny.@optionPath@.bind_address = "127.0.0.1";

      # @option widget = "text"; label = "Trigger threshold"; group = "OpenWakeWord"; description = "Activation threshold between 0.0 and 1.0.";
      ojuny.@optionPath@.threshold = 0.5;

      # @option widget = "spin"; label = "Trigger level"; group = "OpenWakeWord"; min = 1; max = 20;
      ojuny.@optionPath@.trigger_level = 1;

      # @option widget = "text"; label = "Refractory seconds"; group = "OpenWakeWord"; description = "Duration before a wake word can be detected again.";
      ojuny.@optionPath@.refractory_seconds = 2;

      # @option widget = "list"; label = "Custom model directories"; itemLabel = "Directory"; addLabel = "Add directory"; group = "OpenWakeWord"; advanced = true;
      ojuny.@optionPath@.custom_models_directories = [ ];

      # @option widget = "list"; label = "Extra arguments"; itemLabel = "Argument"; addLabel = "Add argument"; group = "OpenWakeWord"; advanced = true;
      ojuny.@optionPath@.extra_args = [ ];
    };
  };
}
