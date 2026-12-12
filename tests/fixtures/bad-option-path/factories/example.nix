{ instance ? null, name ? null, optionPath ? null }:
{ config, lib, ... }:
{
  options."ojuny.example" = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
  };

  config = {
    ojuny.services.example = {
      enable = true;
      displayName = "Quoted path";
      description = "Fixture factory with a quoted option path.";
      port = 0;
      protocol = "http";
      hostName = "quoted-path";
      expose = "proxy";
    };
  };
}
