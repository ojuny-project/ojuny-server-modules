{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "restic-rest-server: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "restic-rest-server";
    resolvedOptionPath = if optionPath != null then optionPath else "restic_rest_server";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the standalone Restic REST repository server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "restic";
        description = "DNS label used in the service registry.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8000;
        description = "Restic REST server port.";
      };

      bind_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address the REST server listens on.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "vpn-only"
          "direct"
        ];
        default = "local";
        description = "How the Restic REST endpoint is reachable.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/restic-rest-server";
        description = "Directory holding restic repositories.";
      };

      append_only = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow creating backups but forbid modification and deletion.";
      };

      private_repos = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Restrict each user to a same-name repository subdirectory.";
      };

      prometheus = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Expose Prometheus metrics at /metrics.";
      };

      htpasswd_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional htpasswd file for HTTP basic authentication.";
      };

      open_firewall = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Open the Restic REST server port in the firewall.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.restic.server = {
        enable = true;
        listenAddress = "${cfg.bind_address}:${toString cfg.port}";
        dataDir = cfg.data_dir;
        appendOnly = cfg.append_only;
        htpasswd-file = cfg.htpasswd_file;
        privateRepos = cfg.private_repos;
        prometheus = cfg.prometheus;
      };

      networking.firewall.allowedTCPPorts = lib.optional cfg.open_firewall cfg.port;

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Restic REST server";
        description = "Restic repository REST backend";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.enable = false;
      };
    };
  }
