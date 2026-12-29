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
      # @option widget = "switch"; label = "Enable @name@"; group = "Graylog";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Graylog"; min = 1; max = 65535; description = "Graylog web and API port.";
      ojuny.@optionPath@.port = 9000;

      # @option widget = "text"; label = "Subdomain"; group = "Graylog"; description = "Subdomain label. The internal FQDN is <host_name>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "graylog";

      # @option widget = "dropdown"; label = "Exposure"; group = "Graylog"; choices = [ "direct" "proxy" ]; description = "Proxy requires the reverse proxy page to be enabled.";
      ojuny.@optionPath@.expose = "proxy";

      # @option widget = "text"; label = "Data directory"; group = "Paths"; advanced = true; description = "Graylog configuration, journal, plugin and secret directory.";
      ojuny.@optionPath@.data_dir = "/var/lib/ojuny/graylog";

      # @option widget = "text"; label = "Root user"; group = "Graylog"; advanced = true; description = "Graylog administrator user name.";
      ojuny.@optionPath@.root_username = "admin";

      # @option widget = "text"; label = "MongoDB URI"; group = "Dependencies"; advanced = true; description = "MongoDB connection URI used by Graylog.";
      ojuny.@optionPath@.mongodb_uri = "mongodb://127.0.0.1:27017/graylog";

      # @option widget = "list"; label = "OpenSearch endpoints"; itemLabel = "Endpoint"; addLabel = "Add endpoint"; group = "Dependencies"; advanced = true; description = "OpenSearch HTTP endpoints used by Graylog.";
      ojuny.@optionPath@.opensearch_urls = [ "http://127.0.0.1:9200" ];
    };
  };
}
