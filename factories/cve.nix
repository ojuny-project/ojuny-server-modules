{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "cve: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "cve";
  resolvedOptionPath = if optionPath != null then optionPath else "cve";
  cfg = config.ojuny.${resolvedOptionPath};
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run the CVE scanner and its web panel.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "cve";
      description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
    };

    public_host = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional public FQDN served by the reverse proxy with TLS.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 8789;
      description = "Loopback port used by the panel. Avoids the WireGuard portal statistics port 8788.";
    };

    allowed_groups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "wheel" ];
      description = "System groups allowed to sign in and add flakes.";
    };

    anonymous_view = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Allow unauthenticated read-only access.";
    };

    scan_interval = lib.mkOption {
      type = lib.types.ints.positive;
      default = 21600;
      description = "Seconds between scans of each registered flake.";
    };

    retention_scans = lib.mkOption {
      type = lib.types.ints.positive;
      default = 20;
      description = "Number of scans retained per flake.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.ojuny.proxy.enable;
        message = "The CVE scanner panel requires the reverse proxy to be enabled.";
      }
    ];

    services.nix-cve = {
      enable = true;
      listenAddress = "127.0.0.1";
      port = cfg.port;
      openFirewall = false;
      allowRemote = false;
      allowedGroups = cfg.allowed_groups;
      anonymousView = cfg.anonymous_view;
      scanInterval = cfg.scan_interval;
      retentionScans = cfg.retention_scans;
      worker.enable = true;
    };

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "CVE scanner";
      description = "Vulnerability scans of registered flakes";
      port = cfg.port;
      protocol = "http";
      hostName = cfg.host_name;
      publicHost = cfg.public_host;
      expose = "proxy";
      proxy.localOnly = true;
      dashboard.category = "Services";
    };
  };
}
