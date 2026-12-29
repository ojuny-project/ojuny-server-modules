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
      # @option widget = "switch"; label = "Enable @name@"; group = "go2rtc";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "go2rtc"; min = 1; max = 65535; description = "go2rtc API and WebRTC listener port.";
      ojuny.@optionPath@.port = 1984;

      # @option widget = "text"; label = "Subdomain"; group = "go2rtc"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "go2rtc";

      # @option widget = "dropdown"; label = "Exposure"; group = "go2rtc"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Streams"; group = "go2rtc"; advanced = true; description = "Camera stream definitions keyed by stream name, matching the go2rtc streams configuration.";
      ojuny.@optionPath@.streams = { };
    };
  };
}
