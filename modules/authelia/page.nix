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
      # @option widget = "switch"; label = "Enable @name@"; group = "Authelia"; description = "Run Authelia as an SSO and forward-auth portal.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Authelia"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 9091;

      # @option widget = "text"; label = "Subdomain"; group = "Authelia"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "auth";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "Authelia"; choices = [ "proxy" "direct" ];
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "State directory"; group = "Authelia"; advanced = true;
      ojuny.@optionPath@.state_dir = "/var/lib/ojuny/authelia";

      # @option widget = "dropdown"; label = "Theme"; group = "Authelia"; choices = [ "light" "dark" "grey" "auto" ]; advanced = true;
      ojuny.@optionPath@.theme = "auto";

      # @option widget = "dropdown"; label = "Default 2FA method"; group = "Authelia"; choices = [ "" "totp" "webauthn" "mobile_push" ]; advanced = true;
      ojuny.@optionPath@.default_2fa_method = "totp";

      # @option widget = "dropdown"; label = "Log level"; group = "Authelia"; choices = [ "trace" "debug" "info" "warn" "error" ]; advanced = true;
      ojuny.@optionPath@.log_level = "info";

      # @option widget = "dropdown"; label = "Default policy"; group = "Access control"; choices = [ "deny" "one_factor" "two_factor" "bypass" ];
      ojuny.@optionPath@.default_policy = "one_factor";

      # @option widget = "text"; label = "Session cookie domain"; group = "Session"; advanced = true; nullable = true;
      ojuny.@optionPath@.session_domain = null;
    };
  };
}
