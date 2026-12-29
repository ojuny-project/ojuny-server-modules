{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "home-assistant: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "home-assistant";
    resolvedOptionPath = if optionPath != null then optionPath else "home_assistant";
    cfg = config.ojuny.${resolvedOptionPath};

    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    fqdn = "${cfg.host_name}.${serviceDomain}";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    externalUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else if cfg.expose == "proxy" then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${fqdn}"
      else
        "http://${fqdn}:${toString cfg.port}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Home Assistant home automation hub.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 8123;
        description = "Home Assistant frontend and API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "homeassistant";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with the public TLS certificate.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Home Assistant directly or through the reverse proxy.";
      };

      config_dir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/homeassistant";
        description = "Home Assistant configuration and state directory.";
      };

      name = lib.mkOption {
        type = lib.types.str;
        default = "Home";
        description = "Home Assistant location name.";
      };

      latitude = lib.mkOption {
        type = lib.types.str;
        default = "0";
        description = "Latitude used for sunrise, sunset and solar calculations.";
      };

      longitude = lib.mkOption {
        type = lib.types.str;
        default = "0";
        description = "Longitude used for sunrise, sunset and solar calculations.";
      };

      extra_components = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Additional Home Assistant components to include in the package, for example mqtt or zha.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.home_assistant.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.home-assistant = {
        enable = true;
        configDir = cfg.config_dir;
        extraComponents = [
          "default_config"
          "met"
          "esphome"
        ]
        ++ cfg.extra_components;
        config = {
          default_config = { };
          homeassistant = {
            name = cfg.name;
            latitude = cfg.latitude;
            longitude = cfg.longitude;
            unit_system = "metric";
            time_zone = if config.time.timeZone != null then config.time.timeZone else "UTC";
          };
          http = {
            server_host = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
            server_port = cfg.port;
            use_x_forwarded_for = cfg.expose == "proxy";
            trusted_proxies = [
              "127.0.0.1"
              "::1"
            ];
            external_url = externalUrl;
          };
          frontend = { };
        };
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Home Assistant";
        description = "Home automation hub";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        proxy.localOnly = true;
        dashboard.category = "Home";
        health.path = "/manifest.json";
      };
    };
  }
