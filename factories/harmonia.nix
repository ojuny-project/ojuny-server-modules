{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "harmonia: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "harmonia";
    resolvedOptionPath = if optionPath != null then optionPath else "harmonia";
    cfg = config.ojuny.${resolvedOptionPath};
    bindAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Harmonia read-only Nix binary cache.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 5000;
        description = "Harmonia binary cache HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "harmonia";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Harmonia directly or through the reverse proxy.";
      };

      priority = lib.mkOption {
        type = lib.types.int;
        default = 50;
        description = "Nix cache priority advertised by Harmonia.";
      };

      sign_key_path = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional path to a Nix secret signing key used to sign the cache.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.harmonia.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      services.harmonia.cache = {
        enable = true;
        settings = {
          bind = "${bindAddress}:${toString cfg.port}";
          priority = cfg.priority;
        };
        signKeyPaths = lib.optional (cfg.sign_key_path != null) cfg.sign_key_path;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Harmonia";
        description = "Read-only Nix binary cache";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        expose = cfg.expose;
        dashboard.category = "Build";
        health.path = "/nix-cache-info";
      };
    };
  }
