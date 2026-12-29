{
  instance ? null,
  name ? null,
  optionPath ? null,
}:
if instance != null then
  throw "tika: instance must be null for a service module"
else
  { config, lib, ... }:
  let
    resolvedName = if name != null then name else "tika";
    resolvedOptionPath = if optionPath != null then optionPath else "tika";
    cfg = config.ojuny.${resolvedOptionPath};
  in
  {
    options.ojuny.${resolvedOptionPath} = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Run the Apache Tika text extraction API.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 9998;
        description = "Apache Tika HTTP port.";
      };

      listen_address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Apache Tika listen address.";
      };

      enable_ocr = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Include Tesseract OCR support in the Tika server.";
      };
    };

    config = lib.mkIf cfg.enable {
      services.tika = {
        enable = true;
        listenAddress = cfg.listen_address;
        port = cfg.port;
        enableOcr = cfg.enable_ocr;
        openFirewall = false;
      };

      ojuny.services.${resolvedName} = {
        enable = true;
        displayName = "Apache Tika";
        description = "Document text extraction API";
        port = cfg.port;
        protocol = "http";
        hostName = resolvedName;
        expose = "local";
        dashboard.enable = false;
      };
    };
  }
