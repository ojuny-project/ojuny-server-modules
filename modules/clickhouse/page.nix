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
      # @option widget = "switch"; label = "Enable @name@"; group = "ClickHouse"; description = "Run the ClickHouse column-oriented analytics database.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "text"; label = "Subdomain"; group = "ClickHouse"; description = "Subdomain label for the HTTP interface. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "clickhouse";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "HTTP port"; group = "ClickHouse"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 8123;

      # @option widget = "spin"; label = "TCP port"; group = "ClickHouse"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.tcp_port = 9000;

      # @option widget = "spin"; label = "Metrics port"; group = "Monitoring"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.metrics_port = 9363;

      # @option widget = "dropdown"; label = "Exposure"; group = "ClickHouse"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Default user password hash"; group = "Access"; advanced = true; description = "Optional SHA-256 hex password hash for the default ClickHouse user.";
      ojuny.@optionPath@.default_user_password_sha256 = "";
    };
  };
}
