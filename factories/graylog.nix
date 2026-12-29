{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "graylog: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "graylog";
    resolvedOptionPath = if optionPath != null then optionPath else "graylog";
    cfg = config.ojuny.${resolvedOptionPath};

    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    secretFile = "${cfg.data_dir}/secrets.env";
    rootPasswordFile = "${cfg.data_dir}/root-password";
    configFile = "${cfg.data_dir}/graylog.conf";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Graylog central log management.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9000;
        description = "Graylog web and API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "graylog";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Graylog directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/graylog";
        description = "Graylog configuration, journal, plugin and secret directory.";
      };

      root_username = lib.mkOption {
        type = lib.types.str;
        default = "admin";
        description = "Graylog administrator user name.";
      };

      mongodb_uri = lib.mkOption {
        type = lib.types.str;
        default = "mongodb://127.0.0.1:27017/graylog";
        description = "MongoDB connection URI used by Graylog.";
      };

      opensearch_urls = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "http://127.0.0.1:9200" ];
        description = "OpenSearch HTTP endpoints used by Graylog.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.graylog.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      users.groups.graylog = { };

      users.users.graylog = {
        isSystemUser = true;
        group = "graylog";
        home = cfg.data_dir;
        description = "Graylog server daemon user";
      };

      systemd.tmpfiles.rules = [
        "d ${cfg.data_dir} 0750 graylog graylog -"
        "d ${cfg.data_dir}/data 0750 graylog graylog -"
        "d ${cfg.data_dir}/journal 0750 graylog graylog -"
        "d ${cfg.data_dir}/plugins 0750 graylog graylog -"
      ];

      systemd.services.ojuny-graylog-config = {
        description = "Generate the Graylog configuration and secrets";
        wantedBy = [ "multi-user.target" ];
        before = [ "graylog.service" ];
        path = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0027";
        };
        script = ''
          set -eu
          dir=${lib.escapeShellArg cfg.data_dir}
          install -d -m 0750 -o graylog -g graylog "$dir" "$dir/data" "$dir/journal" "$dir/plugins"

          secret_file="$dir/secrets.env"
          touch "$secret_file"
          chown graylog:graylog "$secret_file"
          chmod 0640 "$secret_file"
          if ! grep -q '^GRAYLOG_PASSWORD_SECRET=' "$secret_file"; then
            printf 'GRAYLOG_PASSWORD_SECRET=%s\n' "$(openssl rand -hex 48)" >> "$secret_file"
          fi

          root_file="$dir/root-password"
          if [ ! -s "$root_file" ]; then
            (umask 0077; printf '%s' "$(openssl rand -hex 16)" > "$root_file")
            chown graylog:graylog "$root_file"
          fi
          root_password="$(cat "$root_file")"
          root_hash="$(printf '%s' "$root_password" | sha256sum | cut -d' ' -f1)"

          node_id_file="$dir/node-id"
          if [ ! -s "$node_id_file" ]; then
            (umask 0027; printf '%s' "$(openssl rand -hex 16)" > "$node_id_file")
            chown graylog:graylog "$node_id_file"
          fi

          password_secret="$(sed -n 's/^GRAYLOG_PASSWORD_SECRET=//p' "$secret_file")"
          cat > "$dir/graylog.conf" <<EOF
          is_master = true
          node_id_file = $node_id_file
          password_secret = $password_secret
          root_username = ${cfg.root_username}
          root_password_sha2 = $root_hash
          http_bind_address = ${bindAddress}:${toString cfg.port}
          elasticsearch_hosts = ${lib.concatStringsSep "," cfg.opensearch_urls}
          mongodb_uri = ${cfg.mongodb_uri}
          message_journal_dir = $dir/journal
          plugin_dir = $dir/plugins
          data_dir = $dir/data
          EOF
          chown graylog:graylog "$dir/graylog.conf"
          chmod 0640 "$dir/graylog.conf"
        '';
      };

      systemd.services.graylog = {
        description = "Graylog Server";
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        requires = [ "ojuny-graylog-config.service" ];
        after = [
          "network-online.target"
          "ojuny-graylog-config.service"
        ];
        environment.GRAYLOG_CONF = configFile;
        path = [
          pkgs.which
          pkgs.procps
          pkgs.bash
        ];
        serviceConfig = {
          User = "graylog";
          Group = "graylog";
          ExecStart = "${pkgs.graylog-6_0}/bin/graylogctl run";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "ojuny-graylog-password";
          runtimeInputs = [
            pkgs.coreutils
            pkgs.sudo
          ];
          text = ''
            set -euo pipefail
            file=${lib.escapeShellArg rootPasswordFile}
            if [ "$(id -u)" -ne 0 ]; then
              exec sudo cat "$file"
            fi
            exec cat "$file"
          '';
        })
      ];

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Graylog";
        description = "Centralized log search and analysis platform";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Logging";
        health.path = "/api/system/health";
      };
    };
  }
