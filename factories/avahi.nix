{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "avahi: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "avahi";
    resolvedOptionPath = if optionPath != null then optionPath else "avahi";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Avahi for local mDNS service discovery.";
      };

      host_name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Host name advertised on the LAN. Null uses the system host name.";
      };

      domain_name = lib.mkOption {
        type = lib.types.str;
        default = "local";
        description = "mDNS domain used for advertisements and browsing.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open UDP port 5353 for mDNS.";
      };

      nssmdns4 = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable the IPv4 mDNS NSS resolver for .local names.";
      };

      nssmdns6 = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable the IPv6 mDNS NSS resolver for .local names.";
      };

      reflector = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Reflect mDNS queries between interfaces.";
      };

      publish_workstation = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Advertise a workstation service for this host.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.avahi = {
        enable = true;
        openFirewall = cfg.open_firewall;
        nssmdns4 = cfg.nssmdns4;
        nssmdns6 = cfg.nssmdns6;
        settings = {
          server = {
            host-name = if cfg.host_name != null then cfg.host_name else config.networking.hostName;
            domain-name = cfg.domain_name;
          };
          publish = {
            disable-publishing = false;
            disable-user-service-publishing = false;
            publish-addresses = true;
            publish-workstation = cfg.publish_workstation;
          };
          reflector.enable-reflector = cfg.reflector;
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Avahi";
        description = "Local mDNS service discovery";
        port = 5353;
        protocol = "udp";
        hostName = resolvedName;
        expose = "local";
        proxy.enable = false;
        dns.enable = false;
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
