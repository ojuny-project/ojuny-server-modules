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
      # @option widget = "switch"; label = "Enable @name@"; group = "Healthchecks";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Healthchecks"; min = 1; max = 65535; description = "Healthchecks web port.";
      ojuny.@optionPath@.port = 8000;

      # @option widget = "text"; label = "Subdomain"; group = "Healthchecks"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "healthchecks";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true; description = "Optional public hostname served by the reverse proxy with the public TLS certificate.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Healthchecks"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Site name"; group = "Healthchecks"; description = "Site name shown in the web interface.";
      ojuny.@optionPath@.site_name = "Healthchecks";

      # @option widget = "switch"; label = "Allow registration"; group = "Healthchecks"; description = "Allow visitors to create new accounts.";
      ojuny.@optionPath@.allow_registration = false;

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true; description = "Healthchecks data directory for static assets and runtime files.";
      ojuny.@optionPath@.data_dir = "/var/lib/healthchecks";

      # @option widget = "text"; label = "Secret key file"; group = "Secrets"; advanced = true; description = "File containing the Django secret key.";
      ojuny.@optionPath@.secret_key_file = "/var/lib/ojuny/healthchecks/secret-key";

      # @option widget = "switch"; label = "Generate secret key"; group = "Secrets"; advanced = true; description = "Generate the secret key file when it is missing.";
      ojuny.@optionPath@.generate_secret_key = true;
    };
  };
}
