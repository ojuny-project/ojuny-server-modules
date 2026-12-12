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
      # @option widget = "switch"; label = "Enable @name@"; group = "Scanner"; description = "Run the vulnerability scanner and its web panel.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "Panel"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "cve";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "Panel"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 8789;

      # @option widget = "list"; label = "Allowed groups"; itemLabel = "Group"; addLabel = "Add group"; group = "Access"; description = "System groups allowed to sign in and add flakes.";
      ojuny.@optionPath@.allowed_groups = [ "wheel" ];

      # @option widget = "switch"; label = "Anonymous view"; group = "Access"; advanced = true; description = "Allow unauthenticated read-only access.";
      ojuny.@optionPath@.anonymous_view = false;

      # @option widget = "spin"; label = "Scan interval"; group = "Scanning"; min = 60; max = 604800; advanced = true;
      ojuny.@optionPath@.scan_interval = 21600;

      # @option widget = "spin"; label = "Scans kept"; group = "Scanning"; min = 1; max = 500; advanced = true;
      ojuny.@optionPath@.retention_scans = 20;
    };
  };
}
