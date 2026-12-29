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
      # @option widget = "switch"; label = "Enable @name@"; group = "Send"; description = "Run Send for expiring encrypted file shares.";
      ojuny.@optionPath@.enable = false;

      # @option widget = "spin"; label = "Port"; group = "Send"; min = 1; max = 65535;
      ojuny.@optionPath@.port = 1443;

      # @option widget = "text"; label = "Subdomain"; group = "Send"; description = "Subdomain label. The internal FQDN is <subdomain>.<server-hostname>.<top-level-domain>.";
      ojuny.@optionPath@.host_name = "send";

      # @option widget = "text"; label = "Public FQDN"; group = "Public access"; advanced = true; nullable = true;
      ojuny.@optionPath@.public_host = null;

      # @option widget = "spin"; label = "Maximum file size"; group = "Send"; min = 1; max = 102400; unit = "MiB";
      ojuny.@optionPath@.max_file_size_mb = 2048;

      # @option widget = "spin"; label = "Default downloads"; group = "Send"; min = 1; max = 1024;
      ojuny.@optionPath@.default_downloads = 1;

      # @option widget = "text"; label = "Redis host"; group = "Redis"; advanced = true;
      ojuny.@optionPath@.redis_host = "127.0.0.1";

      # @option widget = "spin"; label = "Redis port"; group = "Redis"; min = 1; max = 65535; advanced = true;
      ojuny.@optionPath@.redis_port = 6379;

      # @option widget = "text"; label = "Redis password file"; group = "Redis"; advanced = true; nullable = true;
      ojuny.@optionPath@.redis_password_file = null;
    };
  };
}
