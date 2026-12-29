{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "immich: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "immich";
    resolvedOptionPath = if optionPath != null then optionPath else "immich";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    externalDomain =
      if hasPublicHost then
        "https://${cfg.public_host}"
      else if cfg.expose == "proxy" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${fqdn}"
      else
        "http://${fqdn}:${toString cfg.port}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Immich photo and video library.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 2283;
        description = "Immich server HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "immich";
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
        description = "Expose Immich directly or through the reverse proxy.";
      };

      media_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/immich";
        description = "Directory containing uploaded photos and videos.";
      };

      machine_learning = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Run the Immich machine-learning service for faces and object search.";
      };

      machine_learning_port = lib.mkOption {
        type = lib.types.port;
        default = 3003;
        description = "Immich machine-learning service port.";
      };

      acceleration_devices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Device paths exposed to Immich for hardware-accelerated transcoding.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.immich.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      ojuny = {
        databases.postgresql.databases = lib.mkAfter [ "immich" ];
      };

      services.postgresql = {
        extensions = ps: [
          ps.pgvector
          ps.vectorchord
        ];
        settings = {
          shared_preload_libraries = [ "vchord.so" ];
          search_path = "\"$user\", public, vectors";
        };
      };

      services.immich = {
        enable = true;
        host = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
        port = cfg.port;
        mediaLocation = cfg.media_dir;
        database.enable = false;
        redis.enable = true;
        accelerationDevices = cfg.acceleration_devices;
        machine-learning = {
          enable = cfg.machine_learning;
          host = "127.0.0.1";
          port = cfg.machine_learning_port;
        };
        settings = {
          newVersionCheck.enabled = false;
          server.externalDomain = externalDomain;
        };
      };

      systemd.services.postgresql-setup.serviceConfig.ExecStartPost = [
        ''
          ${lib.getExe' config.services.immich.database.package "psql"} -p "${toString config.services.immich.database.port}" -d "${config.services.immich.database.name}" -f "${config.services.immich.database.setupSQL}"
        ''
      ];

      systemd.services.immich-server = {
        requires = [ "postgresql.target" ];
        after = [ "postgresql.target" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Immich";
        description = "Photo and video library";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Media";
        health.path = "/api/server/ping";
      };
    };
  }
