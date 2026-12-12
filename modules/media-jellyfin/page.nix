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
      # @option widget = "switch"; label = "Enable Jellyfin"; group = "Jellyfin";
      ojuny.@optionPath@.enable = false;

      # @option widget = "switch"; label = "Hardware transcoding"; group = "Jellyfin";
      ojuny.@optionPath@.hardware_acceleration = false;

      # @option widget = "dropdown"; label = "Hardware type"; group = "Jellyfin"; choices = [ "none" "amf" "qsv" "nvenc" "v4l2m2m" "vaapi" "rkmpp" ];
      ojuny.@optionPath@.hardware_type = "none";

      # @option widget = "text"; label = "Hardware device"; group = "Jellyfin"; advanced = true;
      ojuny.@optionPath@.hardware_device = "";

      # @option widget = "text"; label = "Jellyfin subdomain"; group = "Jellyfin";
      ojuny.@optionPath@.host_name = "jellyfin";

      # @option widget = "switch"; label = "Enable Seerr"; group = "Seerr";
      ojuny.@optionPath@.seerr.enable = false;

      # @option widget = "spin"; label = "Seerr port"; group = "Seerr"; min = 1; max = 65535;
      ojuny.@optionPath@.seerr.port = 5056;

      # @option widget = "text"; label = "Seerr subdomain"; group = "Seerr";
      ojuny.@optionPath@.seerr.host_name = "seerr";

      # @option widget = "text"; label = "Seerr image"; group = "Seerr"; advanced = true;
      ojuny.@optionPath@.seerr.image = "ghcr.io/seerr-team/seerr:latest";
    };
  };
}
