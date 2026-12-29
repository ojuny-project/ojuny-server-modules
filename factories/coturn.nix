{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "coturn: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "coturn";
    resolvedOptionPath = if optionPath != null then optionPath else "coturn";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    secretDir = builtins.dirOf cfg.auth_secret_file;
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the coturn TURN and STUN relay.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "coturn";
        description = "DNS label used for the TURN relay service record.";
      };

      realm = lib.mkOption {
        type = lib.types.str;
        default = serviceDomain;
        description = "TURN authentication realm.";
      };

      listening_port = lib.mkOption {
        type = lib.types.port;
        default = 3478;
        description = "TURN and STUN listener port for UDP and TCP.";
      };

      tls_port = lib.mkOption {
        type = lib.types.port;
        default = 5349;
        description = "TURN listener port for TLS and DTLS.";
      };

      min_port = lib.mkOption {
        type = lib.types.port;
        default = 49152;
        description = "Lower bound of the relay port range.";
      };

      max_port = lib.mkOption {
        type = lib.types.port;
        default = 65535;
        description = "Upper bound of the relay port range.";
      };

      listening_ips = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Listener IP addresses. Empty uses all system addresses.";
      };

      relay_ips = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Relay IP addresses. Empty lets coturn choose the local address.";
      };

      external_ip = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional external IP address advertised behind NAT.";
      };

      auth_secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/coturn/turn-secret";
        description = "File containing the shared TURN REST authentication secret.";
      };

      generate_secret = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Generate the TURN REST authentication secret when the file is missing or empty.";
      };

      cert_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional TLS certificate file for TLS and DTLS TURN listeners.";
      };

      pkey_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional TLS private key file for TLS and DTLS TURN listeners.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "local"
        ];
        default = "direct";
        description = "Open the TURN ports on the server interface directly or keep them local only.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.coturn = {
        enable = true;
        listening-port = cfg.listening_port;
        tls-listening-port = cfg.tls_port;
        min-port = cfg.min_port;
        max-port = cfg.max_port;
        listening-ips = cfg.listening_ips;
        relay-ips = cfg.relay_ips;
        realm = cfg.realm;
        lt-cred-mech = true;
        use-auth-secret = true;
        static-auth-secret-file = cfg.auth_secret_file;
        cert = cfg.cert_file;
        pkey = cfg.pkey_file;
        no-tls = cfg.cert_file == null || cfg.pkey_file == null;
        no-dtls = cfg.cert_file == null || cfg.pkey_file == null;
        no-cli = true;
        cli-ip = "127.0.0.1";
        extraConfig = lib.optionalString (cfg.external_ip != null) "external-ip=${cfg.external_ip}\n";
      };

      systemd.tmpfiles.rules = [
        "d ${secretDir} 0750 root turnserver -"
      ];

      systemd.services.ojuny-coturn-secret = lib.mkIf cfg.generate_secret {
        description = "Generate the coturn TURN REST authentication secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "coturn.service" ];
        after = [ "systemd-tmpfiles-setup.service" ];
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
          file=${lib.escapeShellArg cfg.auth_secret_file}
          install -d -m 0750 "$(dirname "$file")"
          touch "$file"
          chmod 0640 "$file"
          chown root:turnserver "$file"
          if ! grep -q . "$file"; then
            openssl rand -hex 32 > "$file"
            chmod 0640 "$file"
            chown root:turnserver "$file"
          fi
        '';
      };

      systemd.services.coturn = lib.mkIf cfg.generate_secret {
        wants = [ "ojuny-coturn-secret.service" ];
        after = [ "ojuny-coturn-secret.service" ];
      };

      networking.firewall = lib.mkIf (cfg.expose == "direct") {
        allowedTCPPorts = [
          cfg.listening_port
          cfg.tls_port
        ];
        allowedUDPPorts = [
          cfg.listening_port
          cfg.tls_port
        ];
        allowedTCPPortRanges = [
          {
            from = cfg.min_port;
            to = cfg.max_port;
          }
        ];
        allowedUDPPortRanges = [
          {
            from = cfg.min_port;
            to = cfg.max_port;
          }
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Coturn";
        description = "TURN and STUN relay";
        port = cfg.listening_port;
        protocol = "udp";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.enable = false;
        health.enable = false;
      };
    };
  }
