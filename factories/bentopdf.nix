{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "bentopdf: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "bentopdf";
    resolvedOptionPath = if optionPath != null then optionPath else "bentopdf";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    package = if cfg.simple_mode then pkgs.bentopdf else pkgs.bentopdf.override { simpleMode = false; };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Serve the BentoPDF static client-side PDF toolkit.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8097;
        description = "Internal HTTP port for the BentoPDF static files.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "bentopdf";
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
        description = "Expose BentoPDF directly or through the reverse proxy.";
      };

      simple_mode = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Serve the simplified privacy-focused build without marketing content.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "BentoPDF with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.bentopdf = {
        enable = true;
        domain = fqdn;
        inherit package;
        nginx = {
          enable = true;
          virtualHost = {
            listen = [
              {
                addr = bind;
                port = cfg.port;
                ssl = false;
              }
            ];
            serverAliases = lib.optional (cfg.public_host != null) cfg.public_host;
            enableACME = false;
            forceSSL = false;
            onlySSL = false;
            addSSL = false;
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "BentoPDF";
        description = "Client-side PDF editing toolkit";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Office";
      };
    };
  }
