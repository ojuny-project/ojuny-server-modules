{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "firefly-iii-data-importer: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "firefly-iii-data-importer";
    resolvedOptionPath = if optionPath != null then optionPath else "firefly_iii_data_importer";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    serviceHost = if hasPublicHost then cfg.public_host else fqdn;
    serviceScheme = if hasPublicHost && config.ojuny.proxy.tls then "https" else "http";
    appUrl = "${serviceScheme}://${serviceHost}";
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    firefly = config.ojuny.firefly_iii or { };
    fireflyHost = firefly.host_name or "firefly";
    fireflyPublic = firefly.public_host or null;
    derivedFireflyUrl =
      if fireflyPublic != null && fireflyPublic != "" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${fireflyPublic}"
      else
        "http://${fireflyHost}.${serviceDomain}";
    fireflyUrl =
      if cfg.firefly_url != null && cfg.firefly_url != "" then cfg.firefly_url else derivedFireflyUrl;
    importerSettings = {
      APP_ENV = "production";
      APP_URL = appUrl;
      LOG_CHANNEL = "stderr";
      FIREFLY_III_URL = fireflyUrl;
    }
    // lib.optionalAttrs (cfg.access_token_file != null && cfg.access_token_file != "") {
      FIREFLY_III_ACCESS_TOKEN_FILE = cfg.access_token_file;
    };
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Firefly III Data Importer companion service.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8092;
        description = "HTTP port for the importer web interface.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "firefly-importer";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served with TLS by the reverse proxy.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose the importer directly or through the reverse proxy.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/firefly-iii-data-importer";
        description = "Data importer state directory.";
      };

      firefly_url = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Base URL of Firefly III. Empty derives it from the firefly-iii module.";
      };

      access_token_file = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "File containing the Firefly III personal access token.";
      };

      settings = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Additional importer environment settings.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = (firefly.enable or false);
          message = "ojuny.${resolvedOptionPath}.enable requires the firefly-iii module to be enabled.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.${resolvedOptionPath}.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.firefly-iii-data-importer = {
        enable = true;
        dataDir = cfg.data_dir;
        virtualHost = serviceHost;
        settings = lib.recursiveUpdate importerSettings cfg.settings;
      };

      services.nginx = {
        enable = true;
        virtualHosts.${fqdn} = {
          listen = [
            {
              addr = bindAddress;
              port = cfg.port;
              ssl = false;
            }
          ];
          root = "${config.services.firefly-iii-data-importer.package}/public";
          locations = {
            "/" = {
              tryFiles = "$uri $uri/ /index.php?$query_string";
              index = "index.php";
              extraConfig = ''
                sendfile off;
              '';
            };
            "~ \\.php$" = {
              extraConfig = ''
                include ${config.services.nginx.package}/conf/fastcgi_params;
                fastcgi_param SCRIPT_FILENAME $request_filename;
                fastcgi_param modHeadersAvailable true;
                fastcgi_pass unix:${config.services.phpfpm.pools.firefly-iii-data-importer.socket};
              '';
            };
          };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Firefly III Data Importer";
        description = "Transaction import companion";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Finance";
        health.path = "/";
      };
    };
  }
