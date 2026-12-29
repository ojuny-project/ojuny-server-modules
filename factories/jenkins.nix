{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "jenkins: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "jenkins";
    resolvedOptionPath = if optionPath != null then optionPath else "jenkins";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Jenkins as the local CI automation server.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8087;
        description = "Jenkins HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "jenkins";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Jenkins directly or through the reverse proxy.";
      };

      home_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/jenkins";
        description = "Jenkins home and job state directory.";
      };

      java_options = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "-Xmx1g" ];
        description = "Extra Java runtime options for the Jenkins process.";
      };
    };

    config = {
      ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;

      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      systemd.tmpfiles.rules = lib.mkIf cfg.enable [
        "d ${cfg.home_dir} 0750 jenkins jenkins -"
      ];

      services.jenkins = lib.mkIf cfg.enable {
        enable = true;
        home = cfg.home_dir;
        listenAddress = bindAddress;
        port = cfg.port;
        packages = [
          pkgs.git
          pkgs.nix
        ];
        extraJavaOptions = cfg.java_options;
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Jenkins";
        description = "CI automation server";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Build";
      };
    };
  }
