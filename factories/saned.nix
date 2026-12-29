{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "saned: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "saned";
    resolvedOptionPath = if optionPath != null then optionPath else "saned";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the SANE network scanner daemon (saned).";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "scanner";
        description = "DNS label used in the service registry.";
      };

      allowed_networks = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Additional client networks or hosts permitted by saned.conf.";
      };

      extra_config = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Extra saned.conf lines appended after the allowed networks.";
      };

      probe_hosts = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Remote SANE hosts probed by local clients through hardware.sane.netConf.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open TCP port 6566 for saned.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.saned = {
        enable = true;
        extraConfig = lib.concatStringsSep "\n" (
          lib.filter (line: line != "") (cfg.allowed_networks ++ [ cfg.extra_config ])
        );
      };

      hardware.sane = {
        enable = true;
        netConf = lib.optionalString (cfg.probe_hosts != [ ]) (
          lib.concatStringsSep "\n" cfg.probe_hosts + "\n"
        );
      };

      networking.firewall.allowedTCPPorts = lib.optional cfg.open_firewall 6566;

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "SANE scanner daemon";
        description = "Local network scanner access service";
        port = 6566;
        protocol = "tcp";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
