{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "nzbget: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "nzbget";
    resolvedOptionPath = if optionPath != null then optionPath else "nzbget";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run NZBGet as a Usenet download client.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 6789;
        description = "NZBGet web UI and control port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "nzbget";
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
        description = "Expose NZBGet directly or through the reverse proxy.";
      };

      download_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/nzbget";
        description = "NZBGet download root. Completed and incomplete directories are created below it.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.nzbget.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.nzbget = {
        enable = true;
        settings = {
          ControlIP = listenAddress;
          ControlPort = cfg.port;
          MainDir = cfg.download_dir;
          DestDir = "${cfg.download_dir}/completed";
          InterDir = "${cfg.download_dir}/incomplete";
        };
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.download_dir} 0750 nzbget nzbget -"
        "d ${cfg.download_dir}/completed 0750 nzbget nzbget -"
        "d ${cfg.download_dir}/incomplete 0750 nzbget nzbget -"
      ];

      systemd.services.nzbget = {
        after = [ "systemd-tmpfiles-setup.service" ];
        serviceConfig.ReadWritePaths = [ cfg.download_dir ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "NZBGet";
        description = "Usenet download client";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "Media";
      };
    };
  }
