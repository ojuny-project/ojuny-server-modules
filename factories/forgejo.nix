{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "forgejo: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "forgejo";
    resolvedOptionPath = if optionPath != null then optionPath else "forgejo";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serviceHost = if hasPublicHost then cfg.public_host else fqdn;
    serviceScheme = if hasPublicHost && config.ojuny.proxy.tls then "https" else "http";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    rootUrl = "${serviceScheme}://${serviceHost}/";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Forgejo Git forge.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3001;
        description = "HTTP port for the Forgejo web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "forgejo";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Forgejo directly or through the reverse proxy.";
      };

      ssh_port = lib.mkOption {
        type = lib.types.port;
        default = 2222;
        description = "Port announced and used by the built-in Forgejo SSH server.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/forgejo";
        description = "Forgejo state directory for repositories, LFS and configuration.";
      };

      enable_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow new users to register themselves.";
      };

      actions_enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable Forgejo Actions.";
      };

      packages_enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable package and container registries.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.postgresql.enable = lib.mkDefault true;

      services.forgejo = {
        enable = true;
        stateDir = cfg.state_dir;
        lfs.enable = true;
        database = {
          type = "postgres";
          name = "forgejo";
          user = "forgejo";
          createDatabase = true;
        };
        settings = {
          server = {
            HTTP_ADDR = bindAddress;
            HTTP_PORT = cfg.port;
            DOMAIN = serviceHost;
            ROOT_URL = rootUrl;
            SSH_DOMAIN = serviceHost;
            SSH_PORT = cfg.ssh_port;
            SSH_LISTEN_PORT = cfg.ssh_port;
            START_SSH_SERVER = true;
          };
          service = {
            DISABLE_REGISTRATION = !cfg.enable_registration;
          };
          actions = {
            ENABLED = cfg.actions_enable;
          };
          packages = {
            ENABLED = cfg.packages_enable;
          };
          repository = {
            DEFAULT_BRANCH = "main";
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Forgejo";
        description = "Lightweight Git forge";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        proxy.websockets = true;
        dashboard.category = "Development";
        health.path = "/api/healthz";
      };
    };
  }
