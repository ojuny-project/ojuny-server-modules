{ instance ? null, name ? null, optionPath ? null }:
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "backup-example";
in
{
  options.ojuny.backup-example = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = {
    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Backup example";
      description = "Fixture factory with a backup option.";
      port = 0;
      protocol = "http";
      hostName = resolvedName;
      expose = "proxy";
    };

    ojuny.backup.enable = lib.mkDefault true;
  };
}
