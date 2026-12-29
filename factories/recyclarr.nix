{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "recyclarr: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "recyclarr";
    resolvedOptionPath = if optionPath != null then optionPath else "recyclarr";
    cfg = config.ojuny.${resolvedOptionPath};

    secretDir = "/var/lib/ojuny/recyclarr";
    radarrKeyFile = "${secretDir}/radarr-api-key";
    sonarrKeyFile = "${secretDir}/sonarr-api-key";

    configuration = lib.mkMerge [
      (lib.mkIf cfg.radarr.enable {
        radarr = {
          "${resolvedName}-movies" = {
            base_url = cfg.radarr.url;
            api_key._secret = radarrKeyFile;
            quality_definition.type = "movie";
            include = [
              {
                template = cfg.radarr.template;
                quality_profile = cfg.radarr.profile;
              }
            ];
          };
        };
      })
      (lib.mkIf cfg.sonarr.enable {
        sonarr = {
          "${resolvedName}-series" = {
            base_url = cfg.sonarr.url;
            api_key._secret = sonarrKeyFile;
            quality_definition.type = "series";
            include = [
              {
                template = cfg.sonarr.template;
                quality_profile = cfg.sonarr.profile;
              }
            ];
          };
        };
      })
    ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Recyclarr to synchronize TRaSH quality profiles and custom formats.";
      };

      schedule = lib.mkOption {
        type = lib.types.str;
        default = "daily";
        description = "Systemd calendar schedule for synchronization.";
      };

      command = lib.mkOption {
        type = lib.types.str;
        default = "sync";
        description = "Recyclarr command to run.";
      };

      radarr = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Synchronize the Radarr instance.";
        };

        url = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:7878";
          description = "Radarr base URL.";
        };

        config_file = lib.mkOption {
          type = lib.types.str;
          default = "/var/lib/ojuny/media-config/radarr/config.xml";
          description = "Radarr config.xml used to extract the API key.";
        };

        template = lib.mkOption {
          type = lib.types.str;
          default = "Radarr - HD Bluray + WEB";
          description = "Recyclarr template name to include.";
        };

        profile = lib.mkOption {
          type = lib.types.str;
          default = "HD-1080p";
          description = "Quality profile to assign.";
        };
      };

      sonarr = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Synchronize the Sonarr instance.";
        };

        url = lib.mkOption {
          type = lib.types.str;
          default = "http://127.0.0.1:8989";
          description = "Sonarr base URL.";
        };

        config_file = lib.mkOption {
          type = lib.types.str;
          default = "/var/lib/ojuny/media-config/sonarr/config.xml";
          description = "Sonarr config.xml used to extract the API key.";
        };

        template = lib.mkOption {
          type = lib.types.str;
          default = "Sonarr - WEB-DL - 1080p";
          description = "Recyclarr template name to include.";
        };

        profile = lib.mkOption {
          type = lib.types.str;
          default = "WEB-1080p";
          description = "Quality profile to assign.";
        };
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.radarr.enable || cfg.sonarr.enable;
          message = "Recyclarr needs at least one enabled Servarr target.";
        }
      ];

      services.recyclarr = {
        enable = true;
        schedule = cfg.schedule;
        command = cfg.command;
        configuration = configuration;
      };

      systemd.services.ojuny-recyclarr-secrets = {
        description = "Extract Servarr API keys for Recyclarr";
        before = [ "recyclarr.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = false;
          UMask = "0077";
        };
        script = ''
          set -eu
          secret_dir=${lib.escapeShellArg secretDir}
          install -d -m 0700 "$secret_dir"
          extract_key() {
            source_file="$1"
            target_file="$2"
            key=""
            if [ -r "$source_file" ]; then
              key="$(${pkgs.gnused}/bin/sed -n 's:.*<ApiKey>\(.*\)</ApiKey>.*:\1:p' "$source_file" | ${pkgs.coreutils}/bin/head -n 1)"
            fi
            if [ -z "$key" ]; then
              key="unavailable"
            fi
            printf '%s' "$key" > "$target_file"
            chmod 0600 "$target_file"
          }
          ${lib.optionalString cfg.radarr.enable ''
            extract_key ${lib.escapeShellArg cfg.radarr.config_file} ${lib.escapeShellArg radarrKeyFile}
          ''}
          ${lib.optionalString cfg.sonarr.enable ''
            extract_key ${lib.escapeShellArg cfg.sonarr.config_file} ${lib.escapeShellArg sonarrKeyFile}
          ''}
        '';
      };

      systemd.services.recyclarr = {
        requires = [ "ojuny-recyclarr-secrets.service" ];
        after = [ "ojuny-recyclarr-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Recyclarr";
        description = "TRaSH profile and custom format sync";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
