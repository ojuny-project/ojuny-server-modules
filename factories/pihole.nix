{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "pihole: instance must be null for a service module"
else
{ config, lib, pkgs, ... }:
let
  resolvedName = if name != null then name else "pihole";
  resolvedOptionPath = if optionPath != null then optionPath else "pihole";
  cfg = config.ojuny.${resolvedOptionPath};
  webBind = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Run Pi-hole as an internal DNS service.";
    };

    image = lib.mkOption {
      type = lib.types.str;
      default = "pihole/pihole:latest";
      description = "Pi-hole container image. Pin a tag for reproducibility.";
    };

    dns_port = lib.mkOption {
      type = lib.types.port;
      default = 5335;
      description = "Internal Pi-hole DNS port. The base DNS server forwards here.";
    };

    web_port = lib.mkOption {
      type = lib.types.port;
      default = 8081;
      description = "Pi-hole web UI port.";
    };

    host_name = lib.mkOption {
      type = lib.types.str;
      default = "pihole";
      description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
    };

    expose = lib.mkOption {
      type = lib.types.enum [
        "direct"
        "proxy"
      ];
      default = "proxy";
      description = "Expose the Pi-hole web UI directly or through the reverse proxy.";
    };

    data_dir = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/ojuny/pihole";
      description = "Pi-hole state directory.";
    };

    password_file = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/ojuny/pihole/pihole.env";
      description = "Environment file containing FTLCONF_webserver_api_password=... for the web UI.";
    };

    generate_password = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Generate the Pi-hole web password when the environment file is missing.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.pihole.expose = \"proxy\" requires the reverse proxy to be enabled.";
      }
    ];

    virtualisation.docker.enable = true;
    virtualisation.oci-containers.backend = "docker";

    virtualisation.oci-containers.containers.pihole = {
      image = cfg.image;
      ports = [
        "127.0.0.1:${toString cfg.dns_port}:53/tcp"
        "127.0.0.1:${toString cfg.dns_port}:53/udp"
        "${webBind}:${toString cfg.web_port}:80/tcp"
      ];
      volumes = [
        "${cfg.data_dir}/etc-pihole:/etc/pihole"
        "${cfg.data_dir}/etc-dnsmasq.d:/etc/dnsmasq.d"
      ];
      environment = {
        TZ = if config.time.timeZone != null then config.time.timeZone else "UTC";
        FTLCONF_dns_upstreams = lib.concatStringsSep ";" config.ojuny.dns.upstreams;
      };
      environmentFiles = [ cfg.password_file ];
    };

    systemd.tmpfiles.rules = [
      "d ${cfg.data_dir} 0755 root root -"
      "d ${cfg.data_dir}/etc-pihole 0755 root root -"
      "d ${cfg.data_dir}/etc-dnsmasq.d 0755 root root -"
      "d ${builtins.dirOf cfg.password_file} 0700 root root -"
    ];

    systemd.services.pihole-secrets = lib.mkIf cfg.generate_password {
      description = "Generate the Pi-hole web password";
      wantedBy = [ "multi-user.target" ];
      before = [ "docker-pihole.service" ];
      path = [
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.openssl
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        UMask = "0077";
      };
      script = ''
        set -eu
        file=${lib.escapeShellArg cfg.password_file}
        install -d -m 0700 "$(dirname "$file")"
        touch "$file"
        chmod 0600 "$file"
        if ! grep -q '^FTLCONF_webserver_api_password=' "$file"; then
          printf 'FTLCONF_webserver_api_password=%s\n' "$(openssl rand -hex 16)" >> "$file"
        fi
      '';
    };

    systemd.services.docker-pihole = lib.mkIf cfg.generate_password {
      requires = [ "pihole-secrets.service" ];
      after = [ "pihole-secrets.service" ];
    };

    systemd.services.ojuny-pihole-rotate-password = lib.mkIf cfg.generate_password {
      description = "Rotate the Pi-hole web password";
      path = [
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.openssl
        pkgs.systemd
      ];
      serviceConfig = {
        Type = "oneshot";
        UMask = "0077";
      };
      script = ''
        set -eu
        file=${lib.escapeShellArg cfg.password_file}
        tmp="$file.tmp"
        install -d -m 0700 "$(dirname "$file")"
        if [ -f "$file" ]; then
          grep -v -E '^FTLCONF_webserver_api_password=' "$file" > "$tmp" || true
        else
          : > "$tmp"
        fi
        printf 'FTLCONF_webserver_api_password=%s\n' "$(openssl rand -hex 16)" >> "$tmp"
        install -m 0600 "$tmp" "$file"
        rm -f "$tmp"
        systemctl restart docker-pihole.service
      '';
    };

    environment.systemPackages = [
      (pkgs.writeShellApplication {
        name = "ojuny-pihole-password";
        runtimeInputs = [ pkgs.gnused pkgs.sudo ];
        text = ''
          set -euo pipefail
          file=${lib.escapeShellArg cfg.password_file}
          if [ "$(id -u)" -ne 0 ]; then
            exec sudo sed -n 's/^FTLCONF_webserver_api_password=//p' "$file"
          fi
          exec sed -n 's/^FTLCONF_webserver_api_password=//p' "$file"
        '';
      })
    ]
    ++ lib.optional cfg.generate_password (pkgs.writeShellScriptBin "ojuny-pihole-rotate-password" ''
      set -euo pipefail
      if [ "$(id -u)" -ne 0 ]; then
        exec sudo systemctl start ojuny-pihole-rotate-password.service
      fi
      exec systemctl start ojuny-pihole-rotate-password.service
    '');

    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Pi-hole";
      description = "Internal ad-blocking DNS";
      port = cfg.web_port;
      protocol = "http";
      hostName = cfg.host_name;
      expose = cfg.expose;
      health.path = "/admin/";
      dashboard.category = "Network";
    };
  };
}
