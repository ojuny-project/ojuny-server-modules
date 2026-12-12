{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "<factory>: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "<id>";
  resolvedOptionPath = if optionPath != null then optionPath else "<optionPath>";
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable <name>.";
    };
  };

  config = {
    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "<name>";
      description = "<description>";
      port = 0;
      protocol = "http";
      hostName = resolvedName;
      expose = "proxy";
      dashboard.category = "Services";
    };

    ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;
  };
}
