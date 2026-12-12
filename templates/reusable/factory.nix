{ instance ? null, name ? null, optionPath ? null }:
if instance == null then
  throw "<factory>: instance is required for a reusable module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "<id>_" + instance;
  resolvedOptionPath = if optionPath != null then optionPath else "<optionPath>";
in
{
  options.ojuny.${resolvedOptionPath}.${instance} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable <name> instance ${instance}.";
    };
  };

  config = {
    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "<name> (${instance})";
      description = "<description>";
      port = 0;
      protocol = "http";
      hostName = resolvedName;
      expose = "proxy";
      dashboard.category = "Services";
    };

    ojuny.${resolvedOptionPath}.${instance}.enable = lib.mkDefault false;
  };
}
