{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "trilium: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "trilium";
    resolvedOptionPath = if optionPath != null then optionPath else "trilium";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Trilium hierarchical notes server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8088;
        description = "Trilium HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "trilium";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/trilium";
        description = "Trilium data directory holding the note database and configuration.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional environment file for Trilium secrets and settings.";
      };

      instance_name = lib.mkOption {
        type = lib.types.str;
        default = "Trilium";
        description = "Instance name used to distinguish the Trilium instance.";
      };

      no_authentication = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow unauthenticated access to the web interface.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Trilium requires the reverse proxy to be enabled.";
        }
      ];

      services.trilium-server = {
        enable = true;
        dataDir = cfg.data_dir;
        environmentFile = cfg.environment_file;
        instanceName = cfg.instance_name;
        noAuthentication = cfg.no_authentication;
        host = "127.0.0.1";
        port = cfg.port;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Trilium";
        description = "Hierarchical note-taking server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Notes";
      };
    };
  }
