{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "linkwarden: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "linkwarden";
    resolvedOptionPath = if optionPath != null then optionPath else "linkwarden";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else if cfg.expose == "proxy" then
        "http://${fqdn}"
      else
        "http://${fqdn}:${toString cfg.port}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Linkwarden as a collaborative bookmark and archive manager.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3004;
        description = "Linkwarden HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "linkwarden";
        description = "Subdomain label. The internal FQDN is <hostName>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN used for authentication callbacks.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Linkwarden directly or through the reverse proxy.";
      };

      allow_registration = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Allow new users to register.";
      };

      allow_private_network_access = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow archiving pages hosted on private network addresses.";
      };

      environment_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/linkwarden/linkwarden.env";
        description = "Environment file containing NEXTAUTH_SECRET.";
      };
    };

    config = {
      assertions = lib.optional cfg.enable {
        assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
        message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
      };

      services.postgresql = lib.mkIf cfg.enable {
        ensureDatabases = [ "linkwarden" ];
        ensureUsers = [
          {
            name = "linkwarden";
            ensureDBOwnership = true;
            ensureClauses.login = true;
          }
        ];
      };

      systemd.services.ojuny-linkwarden-secrets = lib.mkIf cfg.enable {
        description = "Generate the Linkwarden NextAuth secret";
        wantedBy = [ "multi-user.target" ];
        before = [
          "linkwarden.service"
          "linkwarden-worker.service"
        ];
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
          file=${lib.escapeShellArg cfg.environment_file}
          install -d -m 0700 "$(dirname "$file")"
          touch "$file"
          chmod 0600 "$file"
          if ! grep -q '^NEXTAUTH_SECRET=' "$file"; then
            printf 'NEXTAUTH_SECRET=%s\n' "$(openssl rand -hex 32)" >> "$file"
          fi
        '';
      };

      systemd.services.linkwarden = lib.mkIf cfg.enable {
        requires = [ "ojuny-linkwarden-secrets.service" ];
        after = [ "ojuny-linkwarden-secrets.service" ];
      };

      systemd.services.linkwarden-worker = lib.mkIf cfg.enable {
        requires = [ "ojuny-linkwarden-secrets.service" ];
        after = [ "ojuny-linkwarden-secrets.service" ];
      };

      services.linkwarden = lib.mkIf cfg.enable {
        enable = true;
        host = bindAddress;
        port = cfg.port;
        openFirewall = false;
        enableRegistration = cfg.allow_registration;
        environmentFile = cfg.environment_file;
        database = {
          createLocally = false;
          name = "linkwarden";
          host = "/run/postgresql";
          port = 5432;
          user = "linkwarden";
        };
        environment = {
          NEXTAUTH_URL = "${baseUrl}/api/v1/auth";
          ALLOW_PRIVATE_NETWORK_ACCESS = if cfg.allow_private_network_access then "true" else "false";
        };
      };

      ojuny.services.${resolvedName} = lib.mkIf cfg.enable {
        enable = true;
        displayName = "Linkwarden";
        description = "Collaborative bookmark and archive manager";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Services";
      };
    };
  }
