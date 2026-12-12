{
  self,
  ...
}:
{
  perSystem =
    { pkgs, lib, ... }:
    {
      checks = import ./default.nix {
        inherit pkgs lib self;
      };
    };
}
