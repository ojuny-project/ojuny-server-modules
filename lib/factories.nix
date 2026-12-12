{
  lib,
}:
{
  root,
}:
let
  directory = root + "/factories";
  entries = if builtins.pathExists directory then builtins.readDir directory else { };
  sources = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".nix" name
  ) entries;
in
lib.mapAttrs' (
  file: _:
  lib.nameValuePair (lib.removeSuffix ".nix" file) (import (directory + "/${file}"))
) sources
