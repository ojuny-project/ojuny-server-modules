# @server-module repo=@repo@ input=@input@ id=@id@ rev=@rev@ backendVersion=@backendVersion@

{ inputs, ... }:
{
  flake.modules.nixos.@moduleName@ = {
    imports = [
      (inputs.@input@.lib.@factory@ {
        name = "@name@";
        optionPath = "@optionRoot@";
        instance = @instance@;
      })
    ];

    config = {
      # @option widget = "switch"; label = "Enable @name@"; group = "Apache Tika"; description = "Run the Apache Tika text extraction API.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Apache Tika"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 9998;

      # @option widget = "text"; label = "Listen address"; group = "Apache Tika"; advanced = true;
      ojuny.@optionPath@.listen_address = "127.0.0.1";

      # @option widget = "switch"; label = "Enable OCR"; group = "Apache Tika"; description = "Include Tesseract OCR support in the Tika server.";
      ojuny.@optionPath@.enable_ocr = true;
    };
  };
}
