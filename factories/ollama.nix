{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "ollama: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "ollama";
    resolvedOptionPath = if optionPath != null then optionPath else "ollama";
    cfg = config.ojuny.${resolvedOptionPath};
    listenAddress = if cfg.expose == "direct" then "0.0.0.0" else "127.0.0.1";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Ollama local LLM runtime.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 11434;
        description = "Ollama HTTP API port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "ollama";
        description = "Subdomain label when the API is exposed through the proxy.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "local"
          "direct"
          "proxy"
        ];
        default = "local";
        description = "Expose the Ollama API locally, directly on all interfaces or through the proxy.";
      };

      load_models = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Models to pull on service start, for example llama3.2 or qwen2.5:7b.";
      };

      sync_models = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Remove installed models that are not listed in load_models.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.ollama.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.ollama = {
        enable = true;
        host = listenAddress;
        port = cfg.port;
        loadModels = cfg.load_models;
        syncModels = cfg.sync_models;
        openFirewall = false;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Ollama";
        description = "Local LLM runtime";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "AI";
        dashboard.enable = cfg.expose != "local";
        health.path = "/";
      };
    };
  }
