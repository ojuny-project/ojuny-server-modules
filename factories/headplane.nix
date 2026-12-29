{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "headplane: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "headplane";
    resolvedOptionPath = if optionPath != null then optionPath else "headplane";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if cfg.base_url != null then
        cfg.base_url
      else if hasPublicHost then
        "https://${cfg.public_host}"
      else if cfg.expose == "proxy" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${fqdn}"
      else
        "http://${fqdn}:${toString cfg.port}";

    headscaleUser = config.services.headscale.user;
    headscaleGroup = config.services.headscale.group;
    headscaleUrl =
      if cfg.headscale_url != null then
        cfg.headscale_url
      else
        "http://127.0.0.1:${toString config.services.headscale.port}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Headplane as the web UI for Headscale.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3006;
        description = "Headplane web interface port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "headplane";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with the public TLS certificate.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Headplane directly or through the reverse proxy.";
      };

      base_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional explicit public base URL used for OIDC callbacks.";
      };

      data_path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/headplane";
        description = "Persistent Headplane data directory.";
      };

      cookie_secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/headplane/cookie-secret";
        description = "File containing the 32-character Headplane cookie secret.";
      };

      generate_cookie_secret = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the cookie secret file when it is missing or invalid.";
      };

      headscale_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional Headscale HTTP API URL. Defaults to the local Headscale loopback port.";
      };

      headscale_api_key_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional file containing a Headscale API key for OIDC, proxy authentication or the agent.";
      };

      enable_agent = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Headplane agent for node metadata. Requires headscale_api_key_file.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.headplane.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = !cfg.enable_agent || cfg.headscale_api_key_file != null;
          message = "ojuny.headplane.enable_agent requires ojuny.headplane.headscale_api_key_file.";
        }
      ];

      systemd.tmpfiles.rules = [
        "d ${cfg.data_path} 0750 ${headscaleUser} ${headscaleGroup} -"
        "d ${cfg.data_path}/agent 0750 ${headscaleUser} ${headscaleGroup} -"
      ];

      services.headplane = {
        enable = true;
        settings = {
          server = {
            host = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
            port = cfg.port;
            base_url = baseUrl;
            cookie_secret_path = cfg.cookie_secret_file;
            cookie_secure = hasPublicHost || (cfg.expose == "proxy" && config.ojuny.proxy.tls);
            data_path = cfg.data_path;
          };
          headscale = {
            url = headscaleUrl;
            api_key_path = cfg.headscale_api_key_file;
          };
          integration.agent =
            if cfg.enable_agent then
              {
                enabled = true;
                work_dir = "${cfg.data_path}/agent";
              }
            else
              null;
        };
      };

      systemd.services.ojuny-headplane-secrets = lib.mkIf cfg.generate_cookie_secret {
        description = "Generate the Headplane cookie secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "headplane.service" ];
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
          file=${lib.escapeShellArg cfg.cookie_secret_file}
          dir="$(dirname "$file")"
          install -d -m 0750 -o ${headscaleUser} -g ${headscaleGroup} "$dir"
          if [ ! -s "$file" ] || [ "$(stat -c %s "$file")" -ne 32 ]; then
            (umask 0077; printf '%s' "$(openssl rand -hex 16)" > "$file")
          fi
          chown ${headscaleUser}:${headscaleGroup} "$file"
          chmod 0400 "$file"
        '';
      };

      systemd.services.headplane = lib.mkIf cfg.generate_cookie_secret {
        requires = [ "ojuny-headplane-secrets.service" ];
        after = [ "ojuny-headplane-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Headplane";
        description = "Web administration UI for Headscale";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Network";
        health.path = "/admin";
      };
    };
  }
