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
      # @option widget = "switch"; label = "Enable @name@"; group = "CryptPad"; description = "Run the CryptPad collaborative document server.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "CryptPad"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "cryptpad";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Port"; group = "CryptPad"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.port = 3000;

      # @option widget = "spin"; label = "HTTP port"; group = "CryptPad"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.http_port = 3001;

      # @option widget = "spin"; label = "Websocket port"; group = "CryptPad"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.websocket_port = 3003;

      # @option widget = "text"; label = "Unsafe origin"; group = "Origins"; advanced = true; nullable = true; description = "Optional public origin used by CryptPad. Defaults to the public FQDN or internal URL.";
      ojuny.@optionPath@.unsafe_origin = null;

      # @option widget = "text"; label = "Safe origin"; group = "Origins"; advanced = true; nullable = true; description = "Optional sandbox origin for CryptPad. Recommended when serving public instances.";
      ojuny.@optionPath@.safe_origin = null;
    };
  };
}
