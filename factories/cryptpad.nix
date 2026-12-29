{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "cryptpad: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "cryptpad";
    resolvedOptionPath = if optionPath != null then optionPath else "cryptpad";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    publicBase =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        null;
    unsafeOrigin =
      if cfg.unsafe_origin != null then
        cfg.unsafe_origin
      else if publicBase != null then
        publicBase
      else
        "http://${fqdn}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the CryptPad collaborative document server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "cryptpad";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3000;
        description = "Loopback port used by the internal nginx front for CryptPad.";
      };

      http_port = lib.mkOption {
        type = lib.types.port;
        default = 3001;
        description = "Internal CryptPad HTTP application port.";
      };

      websocket_port = lib.mkOption {
        type = lib.types.port;
        default = 3003;
        description = "Internal CryptPad websocket port.";
      };

      unsafe_origin = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public origin used by CryptPad. Defaults to the public FQDN or internal URL.";
      };

      safe_origin = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional sandbox origin for CryptPad. Recommended when serving public instances.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "CryptPad requires the reverse proxy to be enabled.";
        }
      ];

      services.cryptpad = {
        enable = true;
        configureNginx = false;
        settings = {
          httpUnsafeOrigin = unsafeOrigin;
          httpSafeOrigin = cfg.safe_origin;
          httpAddress = "127.0.0.1";
          httpPort = cfg.http_port;
          websocketPort = cfg.websocket_port;
          blockDailyCheck = true;
        };
      };

      services.nginx = {
        enable = true;
        virtualHosts.${fqdn} = {
          listen = [
            {
              addr = "127.0.0.1";
              port = cfg.port;
              ssl = false;
            }
          ];
          locations."/cryptpad_websocket" = {
            proxyPass = "http://127.0.0.1:${toString cfg.websocket_port}";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_set_header Host $host;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
              proxy_set_header X-Forwarded-Proto $scheme;
            '';
          };
          locations."/" = {
            proxyPass = "http://127.0.0.1:${toString cfg.http_port}";
            proxyWebsockets = true;
            extraConfig = ''
              client_max_body_size 150m;
              proxy_set_header Host $host;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
              proxy_set_header X-Forwarded-Proto $scheme;
            '';
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "CryptPad";
        description = "Encrypted collaborative documents";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Documents";
        health.path = "/";
      };
    };
  }
