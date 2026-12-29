{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "typesense: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "typesense";
    resolvedOptionPath = if optionPath != null then optionPath else "typesense";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the shared Typesense search backend.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8108;
        description = "Typesense HTTP API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "typesense";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "proxy"
          "direct"
        ];
        default = "proxy";
        description = "Expose Typesense directly or through the reverse proxy.";
      };

      api_key_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/typesense/api-key";
        description = "File containing the Typesense admin API key.";
      };

      generate_api_key = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate a random API key when the key file is empty.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = [
        {
          assertion = !cfg.enable || cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.users.typesense = lib.mkIf cfg.enable {
        isSystemUser = true;
        group = "typesense";
      };

      users.groups.typesense = lib.mkIf cfg.enable { };

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${builtins.dirOf cfg.api_key_file} 0750 root typesense -"
      ];

      systemd.services.ojuny-typesense-secrets = lib.mkIf (cfg.enable && cfg.generate_api_key) {
        description = "Generate the Typesense admin API key";
        wantedBy = [ "multi-user.target" ];
        before = [ "typesense.service" ];
        after = [
          "systemd-sysusers.service"
          "systemd-tmpfiles-setup.service"
        ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.api_key_file}
          install -d -m 0750 -o root -g typesense "$(dirname "$file")"
          touch "$file"
          chown root:typesense "$file"
          chmod 0640 "$file"
          if ! grep -q . "$file"; then
            openssl rand -hex 32 > "$file"
            chown root:typesense "$file"
            chmod 0640 "$file"
          fi
        '';
      };

      services.typesense = lib.mkIf cfg.enable {
        enable = true;
        apiKeyFile = cfg.api_key_file;
        settings.server = {
          data-dir = "/var/lib/typesense";
          api-address = bindAddress;
          api-port = cfg.port;
        };
      };

      systemd.services.typesense = lib.mkIf cfg.enable {
        serviceConfig.DynamicUser = lib.mkForce false;
        requires = lib.optionals cfg.generate_api_key [ "ojuny-typesense-secrets.service" ];
        after = lib.optionals cfg.generate_api_key [ "ojuny-typesense-secrets.service" ];
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Typesense";
        description = "Shared full-text search engine";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/health";
      };
    };
  }
