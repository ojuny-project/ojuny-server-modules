{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "qdrant: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "qdrant";
    resolvedOptionPath = if optionPath != null then optionPath else "qdrant";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Qdrant vector search database.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "qdrant";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 6333;
        description = "Qdrant HTTP API and dashboard port.";
      };

      grpc_port = lib.mkOption {
        type = lib.types.port;
        default = 6334;
        description = "Qdrant gRPC API port.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/qdrant";
        description = "Qdrant storage and snapshot directory.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "proxy"
        ];
        default = "local";
        description = "Keep Qdrant on loopback or expose its HTTP interface through the reverse proxy.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.qdrant = { };
      users.users.qdrant = {
        isSystemUser = true;
        group = "qdrant";
        home = cfg.data_dir;
        description = "Qdrant service user";
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 qdrant qdrant -"
        "d ${cfg.data_dir}/storage 0750 qdrant qdrant -"
        "d ${cfg.data_dir}/snapshots 0750 qdrant qdrant -"
      ];

      services.qdrant = {
        enable = true;
        settings = {
          storage.storage_path = "${cfg.data_dir}/storage";
          storage.snapshots_path = "${cfg.data_dir}/snapshots";
          service.host = "127.0.0.1";
          service.http_port = cfg.port;
          service.grpc_port = cfg.grpc_port;
          service.enable_cors = true;
          telemetry_disabled = true;
        };
      };

      systemd.services.qdrant.serviceConfig.DynamicUser = lib.mkForce false;

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Qdrant";
        description = "Vector search database";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = if cfg.expose == "proxy" then cfg.public_host else null;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.enable = cfg.expose == "proxy";
        dashboard.category = "AI";
        health.path = "/healthz";
        health.enable = cfg.expose == "proxy";
      };
    };
  }
