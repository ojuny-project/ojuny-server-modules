{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "kavita: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "kavita";
    resolvedOptionPath = if optionPath != null then optionPath else "kavita";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Kavita as a comics, manga, and ebook server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5000;
        description = "Kavita HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "kavita";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Kavita directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/kavita";
        description = "Kavita state and library configuration directory.";
      };

      token_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/kavita/token-key";
        description = "File containing the Kavita token signing key.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      systemd.services.ojuny-kavita-secrets = lib.mkIf cfg.enable {
        description = "Generate the Kavita token signing key";
        wantedBy = [ "multi-user.target" ];
        before = [ "kavita.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
        path = [
          pkgs.coreutils
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.token_key_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if [ ! -s "$file" ]; then
            openssl rand -base64 64 | tr -d '\n' > "$file"
          fi
        '';
      };

      systemd.services.kavita = lib.mkIf cfg.enable {
        requires = [ "ojuny-kavita-secrets.service" ];
        after = [ "ojuny-kavita-secrets.service" ];
      };

      services.kavita = lib.mkIf cfg.enable {
        enable = true;
        dataDir = cfg.data_dir;
        settings = {
          Port = cfg.port;
          IpAddresses = bindAddress;
          TokenKey = "@token_key@";
        };
        credentials.token_key = cfg.token_key_file;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Kavita";
        description = "Comics, manga, and ebook server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Media";
      };
    };
  }
