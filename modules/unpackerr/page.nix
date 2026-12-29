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
      # @option widget = "switch"; label = "Enable @name@"; group = "Unpackerr"; description = "Run the archive extraction daemon for completed downloads.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Download root"; group = "Paths"; description = "Fallback download root used when media-stack is not configured.";
      ojuny.@optionPath@.download_root = "/var/lib/ojuny/media/downloads";

      # @option widget = "text"; label = "Config root"; group = "Paths"; advanced = true; description = "Fallback media configuration root used to locate *arr API keys.";
      ojuny.@optionPath@.config_root = "/var/lib/ojuny/media-config";

      # @option widget = "text"; label = "Poll interval"; group = "Unpackerr"; description = "How often *arr applications are polled, in systemd time syntax.";
      ojuny.@optionPath@.interval = "2m";

      # @option widget = "text"; label = "Start delay"; group = "Unpackerr"; description = "Minimum delay before a completed download is queued.";
      ojuny.@optionPath@.start_delay = "1m";

      # @option widget = "text"; label = "Delete delay"; group = "Unpackerr"; description = "Delay before extracted archives are removed after import.";
      ojuny.@optionPath@.delete_delay = "5m";

      # @option widget = "switch"; label = "Delete originals"; group = "Unpackerr"; description = "Delete archives after successful import.";
      ojuny.@optionPath@.delete_orig = false;
    };
  };
}
