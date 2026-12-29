{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "element-web: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "element-web";
    resolvedOptionPath = if optionPath != null then optionPath else "element_web";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    matrixSynapse = config.ojuny.matrix_synapse or { };
    matrixTuwunel = config.ojuny.matrix_tuwunel or { };
    matrixDendrite = config.ojuny.matrix_dendrite or { };
    matrixConfig =
      if matrixSynapse.enable or false then
        matrixSynapse
      else if matrixTuwunel.enable or false then
        matrixTuwunel
      else if matrixDendrite.enable or false then
        matrixDendrite
      else
        null;
    matrixHost = if matrixConfig != null then matrixConfig.host_name or "matrix" else "matrix";
    defaultHomeserverUrl = "http://${matrixHost}.${serviceDomain}";
    defaultServerName =
      if matrixConfig != null && (matrixConfig ? server_name) then
        matrixConfig.server_name
      else
        serviceDomain;
    effectiveHomeserverUrl =
      if cfg.homeserver_url != "" then cfg.homeserver_url else defaultHomeserverUrl;
    effectiveServerName = if cfg.server_name != "" then cfg.server_name else defaultServerName;
    elementPackage = pkgs.element-web.override {
      conf = {
        brand = cfg.brand;
        disable_guests = true;
        show_labs_settings = false;
        default_server_config = {
          "m.homeserver" = {
            base_url = effectiveHomeserverUrl;
            server_name = effectiveServerName;
          };
        };
      };
    };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Serve the Element web client behind the base reverse proxy.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "element";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
        description = "Loopback port used by the internal nginx front for Element.";
      };

      homeserver_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Matrix homeserver base URL embedded in Element config. Empty uses the enabled Matrix module or matrix.<server-hostname>.<domain>.";
      };

      server_name = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Matrix server name embedded in Element config. Empty uses the enabled Matrix module or the base domain.";
      };

      brand = lib.mkOption {
        type = lib.types.str;
        default = "Element";
        description = "Brand label shown by the Element web client.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Element Web requires the reverse proxy to be enabled.";
        }
      ];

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
          root = elementPackage;
          locations."/" = {
            tryFiles = "$uri $uri/ /index.html";
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Element Web";
        description = "Matrix web client";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Communication";
        health.path = "/";
      };
    };
  }
