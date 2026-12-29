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
      # @option widget = "switch"; label = "Enable @name@"; group = "ncps"; description = "Run ncps, a pull-through Nix binary cache proxy.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "ncps"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8501;

      # @option widget = "text"; label = "Subdomain"; group = "ncps"; description = "Subdomain label and cache signing host name.";
      ojuny.@optionPath@.host_name = "ncps";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "dropdown"; label = "Exposure"; group = "ncps"; choices = [ "proxy" "direct" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/ncps";

      # @option widget = "list"; label = "Upstream cache URLs"; itemLabel = "URL"; addLabel = "Add upstream"; group = "Upstream";
      ojuny.@optionPath@.upstream_urls = [ "https://cache.nixos.org" ];

      # @option widget = "list"; label = "Upstream public keys"; itemLabel = "Public key"; addLabel = "Add public key"; group = "Upstream";
      ojuny.@optionPath@.upstream_public_keys = [ "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" ];

      # @option widget = "text"; label = "Maximum cache size"; group = "Storage"; advanced = true; nullable = true; description = "Size limit such as 100G. Leave empty to disable the cap.";
      ojuny.@optionPath@.max_size = null;

      # @option widget = "text"; label = "LRU schedule"; group = "Storage"; advanced = true;
      ojuny.@optionPath@.lru_schedule = "0 2 * * *";

      # @option widget = "switch"; label = "Prometheus metrics"; group = "Monitoring";
      ojuny.@optionPath@.prometheus_enable = true;

      # @option widget = "switch"; label = "Anonymous analytics"; group = "ncps"; advanced = true;
      ojuny.@optionPath@.analytics_reporting = false;

      # @option widget = "text"; label = "Read token file"; group = "Access"; advanced = true; nullable = true; description = "Optional file containing a bearer token required for read requests.";
      ojuny.@optionPath@.token_file = null;

      # @option widget = "switch"; label = "Allow PUT uploads"; group = "Access"; advanced = true;
      ojuny.@optionPath@.allow_put_verb = false;

      # @option widget = "switch"; label = "Allow DELETE requests"; group = "Access"; advanced = true;
      ojuny.@optionPath@.allow_delete_verb = false;

      # @option widget = "switch"; label = "Sign narinfo"; group = "ncps"; advanced = true;
      ojuny.@optionPath@.sign_narinfo = true;
    };
  };
}
