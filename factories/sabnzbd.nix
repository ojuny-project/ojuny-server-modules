{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "sabnzbd: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "sabnzbd";
    resolvedOptionPath = if optionPath != null then optionPath else "sabnzbd";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run SABnzbd Usenet download client.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "sabnzbd";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8082;
        description = "SABnzbd web UI port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose SABnzbd directly or through the reverse proxy.";
      };

      state_dir = lib.mkOption {
        type = lib.types.str;
        default = "sabnzbd";
        description = "State directory name under /var/lib.";
      };

      allow_config_write = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow SABnzbd to write its runtime configuration from the web UI.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.media = { };

      services.sabnzbd = {
        enable = true;
        configFile = null;
        stateDir = cfg.state_dir;
        user = "sabnzbd";
        group = "media";
        openFirewall = false;
        allowConfigWrite = cfg.allow_config_write;
        settings.misc = {
          host = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
          port = cfg.port;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "SABnzbd";
        description = "Usenet download client";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = cfg.expose == "proxy";
        dashboard.category = "Media";
      };
    };
  }
