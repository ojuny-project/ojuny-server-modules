{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "grocy: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "grocy";
    resolvedOptionPath = if optionPath != null then optionPath else "grocy";
    cfg = config.ojuny.${resolvedOptionPath};
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Grocy household and stock management.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8086;
        description = "Loopback port used by the Grocy web server.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "grocy";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with the public TLS certificate.";
      };

      currency = lib.mkOption {
        type = lib.types.str;
        default = "USD";
        description = "ISO 4217 currency code displayed by Grocy.";
      };

      entry_page = lib.mkOption {
        type = lib.types.enum [
          "stock"
          "shoppinglist"
          "recipes"
          "chores"
          "tasks"
          "batteries"
          "equipment"
          "calendar"
          "mealplan"
        ];
        default = "stock";
        description = "Default Grocy home page.";
      };

      data_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/grocy";
        description = "Grocy data directory containing the SQLite database, storage and plugins.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = config.ojuny.proxy.enable;
          message = "Grocy requires the reverse proxy to be enabled.";
        }
      ];

      services.grocy = {
        enable = true;
        hostName = fqdn;
        nginx.enableSSL = false;
        dataDir = cfg.data_dir;
        settings = {
          currency = cfg.currency;
          entryPage = cfg.entry_page;
        };
      };

      services.nginx.virtualHosts.${fqdn} = {
        listen = [
          {
            addr = "127.0.0.1";
            port = cfg.port;
            ssl = false;
          }
        ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Grocy";
        description = "Household and stock management";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = "proxy";
        proxy.localOnly = true;
        dashboard.category = "Home";
        health.path = "/";
      };
    };
  }
