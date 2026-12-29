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
      # @option widget = "switch"; label = "Enable @name@"; group = "Bitwarden"; description = "Run the official Bitwarden Lite self-hosted stack.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Bitwarden"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8087;

      # @option widget = "text"; label = "Subdomain"; group = "Bitwarden"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "bitwarden";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; nullable = true; description = "Public HTTPS hostname. Bitwarden clients require HTTPS.";
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Bitwarden"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Image"; group = "Bitwarden"; advanced = true;
      ojuny.@optionPath@.image = "ghcr.io/bitwarden/lite:latest";

      # @option widget = "text"; label = "State directory"; group = "Bitwarden"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/bitwarden";

      # @option widget = "text"; label = "Installation ID"; group = "Bitwarden"; description = "Installation ID from bitwarden.com/host.";
      ojuny.@optionPath@.installation_id = "";

      # @option widget = "text"; label = "Installation key"; group = "Bitwarden"; description = "Installation key from bitwarden.com/host.";
      ojuny.@optionPath@.installation_key = "";

      # @option widget = "switch"; label = "Admin portal"; group = "Services";
      ojuny.@optionPath@.enable_admin = true;

      # @option widget = "switch"; label = "Events service"; group = "Services"; advanced = true;
      ojuny.@optionPath@.enable_events = false;

      # @option widget = "switch"; label = "Icon service"; group = "Services"; advanced = true;
      ojuny.@optionPath@.enable_icons = true;

      # @option widget = "switch"; label = "SSO service"; group = "Services"; advanced = true;
      ojuny.@optionPath@.enable_sso = false;

      # @option widget = "switch"; label = "Disable registration"; group = "Access"; advanced = true;
      ojuny.@optionPath@.disable_user_registration = false;
    };
  };
}
