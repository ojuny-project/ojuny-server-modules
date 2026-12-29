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
      # @option widget = "switch"; label = "Enable Paperless-ngx"; group = "Paperless"; description = "Run Paperless-ngx document ingestion, OCR, and search.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Paperless"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "paperless";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Paperless"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 28981;

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/paperless";

      # @option widget = "text"; label = "Media directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.media_dir = "/var/lib/ojuny/paperless/media";

      # @option widget = "text"; label = "Consumption directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.consumption_dir = "/var/lib/ojuny/paperless/consume";

      # @option widget = "text"; label = "Admin password file"; group = "Access"; advanced = true;
      ojuny.@optionPath@.admin_password_file = "/var/lib/ojuny/paperless/admin-password";

      # @option widget = "text"; label = "OCR languages"; group = "Documents";
      ojuny.@optionPath@.ocr_language = "eng";

      # @option widget = "switch"; label = "Use Gotenberg and Tika"; group = "Integration"; description = "Convert Office and e-mail documents when the Gotenberg and Tika modules are enabled.";
      ojuny.@optionPath@.enable_tika = true;
    };
  };
}
