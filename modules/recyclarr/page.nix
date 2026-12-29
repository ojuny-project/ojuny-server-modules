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
      # @option widget = "switch"; label = "Enable Recyclarr"; group = "Recyclarr";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Schedule"; group = "Recyclarr"; description = "Systemd calendar schedule, for example daily.";
      ojuny.@optionPath@.schedule = "daily";

      # @option widget = "text"; label = "Command"; group = "Recyclarr"; advanced = true;
      ojuny.@optionPath@.command = "sync";

      # @option widget = "switch"; label = "Sync Radarr"; group = "Radarr";
      ojuny.@optionPath@.radarr.enable = true;

      # @option widget = "text"; label = "Radarr URL"; group = "Radarr";
      ojuny.@optionPath@.radarr.url = "http://127.0.0.1:7878";

      # @option widget = "text"; label = "Radarr config file"; group = "Radarr"; advanced = true;
      ojuny.@optionPath@.radarr.config_file = "/var/lib/ojuny/media-config/radarr/config.xml";

      # @option widget = "text"; label = "Radarr template"; group = "Radarr";
      ojuny.@optionPath@.radarr.template = "Radarr - HD Bluray + WEB";

      # @option widget = "text"; label = "Radarr quality profile"; group = "Radarr";
      ojuny.@optionPath@.radarr.profile = "HD-1080p";

      # @option widget = "switch"; label = "Sync Sonarr"; group = "Sonarr";
      ojuny.@optionPath@.sonarr.enable = true;

      # @option widget = "text"; label = "Sonarr URL"; group = "Sonarr";
      ojuny.@optionPath@.sonarr.url = "http://127.0.0.1:8989";

      # @option widget = "text"; label = "Sonarr config file"; group = "Sonarr"; advanced = true;
      ojuny.@optionPath@.sonarr.config_file = "/var/lib/ojuny/media-config/sonarr/config.xml";

      # @option widget = "text"; label = "Sonarr template"; group = "Sonarr";
      ojuny.@optionPath@.sonarr.template = "Sonarr - WEB-DL - 1080p";

      # @option widget = "text"; label = "Sonarr quality profile"; group = "Sonarr";
      ojuny.@optionPath@.sonarr.profile = "WEB-1080p";
    };
  };
}
