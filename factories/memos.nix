{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "memos: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "memos";
    resolvedOptionPath = if optionPath != null then optionPath else "memos";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    baseUrl =
      if cfg.public_host != null && cfg.public_host != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${fqdn}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the lightweight Memos notes server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "memos";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5230;
        description = "Memos HTTP port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Memos directly or through the reverse proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/memos";
        description = "Memos data directory.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.memos.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.memos = {
        enable = true;
        dataDir = cfg.data_dir;
        openFirewall = false;
        settings = {
          MEMOS_MODE = "prod";
          MEMOS_ADDR = bindAddress;
          MEMOS_PORT = toString cfg.port;
          MEMOS_DATA = cfg.data_dir;
          MEMOS_DRIVER = "sqlite";
          MEMOS_INSTANCE_URL = baseUrl;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Memos";
        description = "Lightweight notes and memos server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Services";
      };
    };
  }
