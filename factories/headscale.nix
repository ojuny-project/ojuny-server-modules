{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "headscale: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "headscale";
    resolvedOptionPath = if optionPath != null then optionPath else "headscale";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serverUrl =
      if cfg.server_url != null then
        cfg.server_url
      else if hasPublicHost then
        "https://${cfg.public_host}"
      else if cfg.expose == "proxy" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${fqdn}"
      else
        "http://${config.networking.hostName}.${config.ojuny.domain}:${toString cfg.port}";
    baseDomain = if cfg.base_domain != null then cfg.base_domain else "tailnet.${config.ojuny.domain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Headscale as a self-hosted Tailscale control server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8087;
        description = "Headscale HTTP API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "headscale";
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
        description = "Expose Headscale directly or through the reverse proxy.";
      };

      server_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional explicit URL that Tailscale clients use to reach Headscale.";
      };

      base_domain = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "MagicDNS base domain. Defaults to tailnet.<domain>.";
      };

      oidc_issuer = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional OpenID Connect issuer URL.";
      };

      oidc_client_id = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "OpenID Connect client ID. Required when oidc_issuer is set.";
      };

      oidc_client_secret_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional file containing the OpenID Connect client secret.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.headscale.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = cfg.oidc_issuer == null || cfg.oidc_client_id != null;
          message = "ojuny.headscale.oidc_issuer requires ojuny.headscale.oidc_client_id.";
        }
      ];

      ojuny = {
        databases.postgresql.databases = lib.mkAfter [ "headscale" ];
      };

      services.headscale = {
        enable = true;
        address = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
        port = cfg.port;
        settings = {
          server_url = serverUrl;
          database = {
            type = "postgres";
            postgres = {
              host = "/run/postgresql";
              port = config.services.postgresql.settings.port;
              name = "headscale";
              user = "headscale";
              password_file = null;
            };
          };
          dns = {
            magic_dns = true;
            base_domain = baseDomain;
            override_local_dns = false;
          };
        }
        // lib.optionalAttrs (cfg.oidc_issuer != null) {
          oidc = {
            issuer = cfg.oidc_issuer;
            client_id = if cfg.oidc_client_id != null then cfg.oidc_client_id else "";
            client_secret_path = cfg.oidc_client_secret_file;
          };
        };
      };

      systemd.services.headscale = {
        requires = [ "postgresql.target" ];
        after = [ "postgresql.target" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Headscale";
        description = "Self-hosted Tailscale control server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Network";
        health.path = "/health";
      };
    };
  }
