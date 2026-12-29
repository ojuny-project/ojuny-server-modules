{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "unpackerr: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "unpackerr";
    resolvedOptionPath = if optionPath != null then optionPath else "unpackerr";
    cfg = config.ojuny.${resolvedOptionPath};
    media = config.ojuny.media or { };
    movies = media.movies or { };
    shows = media.shows or { };
    music = media.music or { };
    moviesEnabled = movies.enable or false;
    showsEnabled = shows.enable or false;
    musicEnabled = music.enable or false;
    anyArr = moviesEnabled || showsEnabled || musicEnabled;
    downloadRoot = media.download_root or cfg.download_root;
    configRoot = media.config_root or cfg.config_root;
    keysDir = "/var/lib/ojuny/unpackerr/keys";
    radarrKey = "${keysDir}/radarr";
    sonarrKey = "${keysDir}/sonarr";
    lidarrKey = "${keysDir}/lidarr";
    arrInstance = port: keyPath: {
      url = "http://127.0.0.1:${toString port}";
      api_key = "filepath:${keyPath}";
      paths = [ downloadRoot ];
      delete_delay = cfg.delete_delay;
      delete_orig = cfg.delete_orig;
    };
    arrSettings =
      lib.optionalAttrs moviesEnabled {
        radarr.main = arrInstance (movies.port or 7878) radarrKey;
      }
      // lib.optionalAttrs showsEnabled {
        sonarr.main = arrInstance (shows.port or 8989) sonarrKey;
      }
      // lib.optionalAttrs musicEnabled {
        lidarr.main = arrInstance (music.port or 8686) lidarrKey;
      };
    keyScript = lib.concatStringsSep "\n" (
      lib.optional moviesEnabled "extract radarr ${lib.escapeShellArg "${configRoot}/radarr/config.xml"}"
      ++ lib.optional showsEnabled "extract sonarr ${lib.escapeShellArg "${configRoot}/sonarr/config.xml"}"
      ++ lib.optional musicEnabled "extract lidarr ${lib.escapeShellArg "${configRoot}/lidarr/config.xml"}"
    );
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the archive extraction daemon for completed downloads.";
      };

      download_root = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media/downloads";
        description = "Fallback download root used when media-stack is not configured.";
      };

      config_root = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/media-config";
        description = "Fallback media configuration root used to locate *arr API keys.";
      };

      interval = lib.mkOption {
        type = lib.types.str;
        default = "2m";
        description = "How often *arr applications are polled, in systemd time syntax.";
      };

      start_delay = lib.mkOption {
        type = lib.types.str;
        default = "1m";
        description = "Minimum delay before a completed download is queued.";
      };

      delete_delay = lib.mkOption {
        type = lib.types.str;
        default = "5m";
        description = "Delay before extracted archives are removed after import.";
      };

      delete_orig = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Delete archives after successful import.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      systemd.services.ojuny-unpackerr-keys = lib.mkIf (cfg.enable && anyArr) {
        description = "Extract *arr API keys for Unpackerr";
        wantedBy = [ "multi-user.target" ];
        before = [ "unpackerr.service" ];
        after = [
          "systemd-sysusers.service"
          "systemd-tmpfiles-setup.service"
          "radarr.service"
          "sonarr.service"
          "lidarr.service"
        ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          dir=${lib.escapeShellArg keysDir}
          install -d -m 0750 -o root -g unpackerr "$dir"
          extract() {
            name="$1"
            source="$2"
            if [ -r "$source" ]; then
              key="$(sed -n 's|.*<ApiKey>\([^<]*\)</ApiKey>.*|\1|p' "$source" | head -n 1)"
              if [ -n "$key" ]; then
                printf '%s' "$key" > "$dir/$name"
                chown root:unpackerr "$dir/$name"
                chmod 0640 "$dir/$name"
              fi
            fi
          }
          ${keyScript}
        '';
      };

      services.unpackerr = lib.mkIf cfg.enable {
        enable = true;
        settings = {
          interval = cfg.interval;
          start_delay = cfg.start_delay;
          webserver.listen_addr = "";
        }
        // arrSettings
        // lib.optionalAttrs (!anyArr) {
          folder.downloads = {
            path = downloadRoot;
            interval = "1s";
            delete_after = "10m";
          };
        };
      };

      systemd.services.unpackerr = lib.mkIf (cfg.enable && anyArr) {
        requires = [ "ojuny-unpackerr-keys.service" ];
        after = [ "ojuny-unpackerr-keys.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Unpackerr";
        description = "Archive extraction daemon";
        port = 0;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
