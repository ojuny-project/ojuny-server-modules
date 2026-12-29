{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "cups: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "cups";
    resolvedOptionPath = if optionPath != null then optionPath else "cups";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "*";
    allowFrom = if cfg.expose == "proxy" then [ "localhost" ] else [ "all" ];
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the CUPS print server with printer sharing.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "cups";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 631;
        description = "CUPS IPP and web interface port.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the CUPS web interface through the proxy or directly on the LAN.";
      };

      default_shared = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Share local printers by default.";
      };

      web_interface = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable the CUPS web interface.";
      };

      enable_hplip = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Include the HPLIP drivers for HP printers.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.cups.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.printing = {
        enable = true;
        listenAddresses = [ "${bindAddress}:${toString cfg.port}" ];
        allowFrom = allowFrom;
        openFirewall = false;
        defaultShared = cfg.default_shared;
        browsing = true;
        webInterface = cfg.web_interface;
        drivers = [ pkgs.gutenprint ] ++ lib.optional cfg.enable_hplip pkgs.hplip;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "CUPS";
        description = "Print server and web interface";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Printing";
        health.path = "/printers";
      };
    };
  }
