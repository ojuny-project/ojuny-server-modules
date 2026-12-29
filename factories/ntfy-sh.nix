{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "ntfy-sh: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "ntfy-sh";
    resolvedOptionPath = if optionPath != null then optionPath else "ntfy_sh";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    publicBase =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        null;
    baseUrl =
      if cfg.base_url != "" then
        cfg.base_url
      else if publicBase != null then
        publicBase
      else
        "http://${cfg.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run ntfy-sh as a push notification server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 2586;
        description = "ntfy HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "ntfy";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose ntfy directly or through the reverse proxy.";
      };

      base_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional public base URL. Empty derives it from public_host or host_name.";
      };

      environment_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional environment file with ntfy configuration and secrets.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.ntfy_sh.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.ntfy-sh = {
        enable = true;
        environmentFile = cfg.environment_file;
        settings = {
          base-url = baseUrl;
          listen-http = "${listenAddress}:${toString cfg.port}";
          behind-proxy = cfg.expose == "proxy";
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "ntfy";
        description = "Push notification server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Notifications";
        health.path = "/v1/health";
      };
    };
  }
