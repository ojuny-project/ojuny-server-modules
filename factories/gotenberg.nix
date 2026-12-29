{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "gotenberg: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "gotenberg";
    resolvedOptionPath = if optionPath != null then optionPath else "gotenberg";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Gotenberg document conversion API.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3001;
        description = "Gotenberg HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "gotenberg";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Gotenberg directly or through the reverse proxy.";
      };

      enable_basic_auth = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Require HTTP basic authentication. Set GOTENBERG_API_BASIC_AUTH_USERNAME and GOTENBERG_API_BASIC_AUTH_PASSWORD in environment_file.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file with Gotenberg credentials or extra settings.";
      };

      disable_download_from = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Reject conversion requests that download remote files through the downloadFrom field.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.gotenberg.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
        {
          assertion = !cfg.enable_basic_auth || cfg.environment_file != null;
          message = "ojuny.gotenberg.enable_basic_auth requires ojuny.gotenberg.environment_file.";
        }
      ];

      services.gotenberg = {
        enable = true;
        port = cfg.port;
        bindIP = listenAddress;
        enableBasicAuth = cfg.enable_basic_auth;
        environmentFile = cfg.environment_file;
        downloadFrom.disable = cfg.disable_download_from;
        chromium.autoStart = true;
        libreoffice.autoStart = true;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Gotenberg";
        description = "Stateless document-to-PDF conversion API";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Services";
        health.path = "/health";
      };
    };
  }
