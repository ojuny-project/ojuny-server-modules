{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "open-webui: instance must be null for a service module"
else
  {
    config,
    lib,
    pkgs,
    ...
  }:
  let
    resolvedName = if name != null then name else "open-webui";
    resolvedOptionPath = if optionPath != null then optionPath else "open_webui";
    cfg = config.ojuny.${resolvedOptionPath};
    ollama = config.ojuny.ollama or { };
    ollamaPort = ollama.port or 11434;
    ollamaUrl =
      if cfg.ollama_url != "" then cfg.ollama_url else "http://127.0.0.1:${toString ollamaPort}";
    serviceDomain = "${config.networking.hostName}.${config.ojuny.domain}";
    listenAddress = if cfg.expose == "proxy" then "127.0.0.1" else "0.0.0.0";
    hasPublicHost = cfg.public_host != null && cfg.public_host != "";
    baseUrl =
      if hasPublicHost then
        "${if config.ojuny.proxy.tls then "https" else "http"}://${cfg.public_host}"
      else
        "http://${cfg.host_name}.${serviceDomain}";
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run Open WebUI for Ollama and compatible LLM APIs.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 3080;
        description = "Open WebUI HTTP port.";
      };

      host_name = lib.mkOption {
        type = lib.types.str;
        default = "open-webui";
        description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      };

      public_host = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional public FQDN served by the reverse proxy with TLS.";
      };

      expose = lib.mkOption {
        type = lib.types.enum [
          "direct"
          "proxy"
        ];
        default = "proxy";
        description = "Expose Open WebUI directly or through the reverse proxy.";
      };

      ollama_url = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Optional Ollama API URL. Empty uses the local ollama module port on loopback.";
      };

      secret_file = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/ojuny/open-webui/webui.env";
        description = "Environment file containing WEBUI_SECRET_KEY.";
      };

      enable_signup = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Allow new Open WebUI account signups.";
      };
    };

    config = lib.mkIf cfg.enable {
      assertions = [
        {
          assertion = ollama.enable or false;
          message = "Open WebUI requires the Ollama service to be enabled.";
        }
        {
          assertion = cfg.expose != "proxy" || config.ojuny.proxy.enable;
          message = "ojuny.open_webui.expose = \"proxy\" requires the reverse proxy to be enabled.";
        }
      ];

      networking.firewall.allowedTCPPorts = lib.mkIf (cfg.expose == "direct") [ cfg.port ];

      services.open-webui = {
        enable = true;
        host = listenAddress;
        port = cfg.port;
        environmentFile = cfg.secret_file;
        openFirewall = false;
        environment = {
          OLLAMA_BASE_URL = ollamaUrl;
          OLLAMA_API_BASE_URL = ollamaUrl;
          WEBUI_URL = baseUrl;
          ENABLE_SIGNUP = if cfg.enable_signup then "True" else "False";
        };
      };

      systemd.services.ojuny-open-webui-secrets = {
        description = "Generate the Open WebUI session secret";
        wantedBy = [ "multi-user.target" ];
        before = [ "open-webui.service" ];
        path = [
          pkgs.coreutils
          pkgs.openssl
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          UMask = "0077";
        };
        script = ''
          set -eu
          file=${lib.escapeShellArg cfg.secret_file}
          install -d -m 0700 "$(dirname "$file")"
          if [ ! -s "$file" ]; then
            printf 'WEBUI_SECRET_KEY=%s\n' "$(openssl rand -hex 32)" > "$file"
          fi
          chmod 0600 "$file"
        '';
      };

      systemd.services.open-webui = {
        requires = [ "ojuny-open-webui-secrets.service" ];
        after = [ "ojuny-open-webui-secrets.service" ];
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Open WebUI";
        description = "Web interface for local LLMs";
        port = cfg.port;
        protocol = "http";
        hostName = cfg.host_name;
        publicHost = cfg.public_host;
        expose = cfg.expose;
        dashboard.category = "AI";
        health.path = "/health";
      };
    };
  }
