{
  lib,
}:
{
  root,
}:
let
  moduleDirectory = root + "/modules";
  moduleEntries = if builtins.pathExists moduleDirectory then builtins.readDir moduleDirectory else { };
  moduleIds = builtins.attrNames (
    lib.filterAttrs (name: type: type == "directory") moduleEntries
  );
  metadataFor = id: builtins.fromJSON (builtins.readFile (moduleDirectory + "/${id}/metadata.json"));
  factoryIds = builtins.filter (id: (metadataFor id).kind != "meta") moduleIds;
  factoryFor = id: {
    name = (metadataFor id).factory;
    value = import (root + "/factories/${id}.nix");
  };
in
builtins.listToAttrs (map factoryFor factoryIds)
