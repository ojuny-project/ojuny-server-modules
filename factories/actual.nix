{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "actual: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "actual";
    resolvedOptionPath = if optionPath != null then optionPath else "actual";
    cfg = config.ojuny.${resolvedOptionPath};
    bind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Actual Budget.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5006;
        description = "Loopback HTTP port for the Actual server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "actual";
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
        description = "Expose Actual directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/actual";
        description = "Directory holding Actual server state, budget files and user files.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "Actual Budget with expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.actual = { };
      users.users.actual = {
        isSystemUser = true;
        group = "actual";
        home = cfg.data_dir;
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0700 actual actual -"
      ];

      services.actual = {
        enable = true;
        user = "actual";
        group = "actual";
        openFirewall = false;
        settings = {
          hostname = bind;
          port = cfg.port;
          dataDir = cfg.data_dir;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Actual Budget";
        description = "Personal budget tracker";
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
