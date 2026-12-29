{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "stirling-pdf: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "stirling-pdf";
    resolvedOptionPath = if optionPath != null then optionPath else "stirling_pdf";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Stirling PDF web toolkit.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8083;
        description = "Stirling PDF HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "stirling-pdf";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      enable_login = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Require Stirling PDF's own login page.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional environment file with initial login credentials and extra settings.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Stirling PDF requires the reverse proxy to be enabled.";
        }
      ];

      services.stirling-pdf = {
        enable = true;
        package = pkgs.stirling-pdf-free;
        environment = {
          SERVER_ADDRESS = "127.0.0.1";
          SERVER_PORT = cfg.port;
          SECURITY_ENABLELOGIN = cfg.enable_login;
          SYSTEM_ENABLEANALYTICS = false;
        };
        environmentFiles = lib.optional (cfg.environment_file != null) cfg.environment_file;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Stirling PDF";
        description = "Web PDF editing and conversion toolkit";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Documents";
      };
    };
  }
