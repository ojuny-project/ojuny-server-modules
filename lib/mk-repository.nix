{
  lib,
}:
let
  patterns = import ./patterns.nix { inherit lib; };
  metadata = import ./metadata.nix { inherit lib; };

  supportedApiVersion = 1;
  supportedBaseContractVersion = 1;

  readAdjacentMetadata =
    moduleId: page:
    let
      file = builtins.dirOf (toString page) + "/metadata.json";
      parsed =
        if builtins.pathExists file then
          builtins.tryEval (builtins.fromJSON (builtins.readFile file))
        else
          {
            success = false;
          };
    in
    {
      inherit file;
      value = if parsed.success then parsed.value else null;
    };

  validateModule =
    {
      name,
      moduleId,
      module,
    }:
    let
      source = "repository ${name} module ${moduleId}";
      fail = message: "${source}: ${message}";
      adjacent =
        if module ? page && builtins.isPath module.page then
          readAdjacentMetadata moduleId module.page
        else
          null;
    in
    if !(builtins.isAttrs module) then
      [ (fail "module must be an attribute set") ]
    else
      metadata.validateFields {
        inherit source module;
        pageKind = "path";
      }
      ++ lib.optional ((module.id or null) != moduleId) (fail "id must equal the modules attribute name")
      ++ lib.optional (
        module ? page && builtins.isPath module.page && !(builtins.pathExists module.page)
      ) (fail "page ${toString module.page} does not exist")
      ++ lib.optional (adjacent != null && !(builtins.isAttrs adjacent.value)) (
        fail "page must sit next to its metadata.json"
      )
      ++ lib.optional (
        adjacent != null && builtins.isAttrs adjacent.value && (adjacent.value.id or null) != moduleId
      ) (fail "adjacent ${adjacent.file} does not describe module ${moduleId}");

  validateLocalReferences =
    {
      name,
      modules,
      moduleId,
    }:
    let
      ids = builtins.attrNames modules;
      references =
        let
          module = modules.${moduleId};
        in
        metadata.entriesReferences (module.dependencies or null)
        ++ metadata.entriesReferences (module.integration or null)
        ++ (if builtins.isList (module.members or null) then module.members else [ ]);
    in
    map
      (
        reference: "repository ${name} module ${moduleId}: ${reference} does not resolve in this repository"
      )
      (
        builtins.filter (
          reference:
          builtins.isString reference
          && patterns.referenceRepository reference == null
          && !(builtins.elem reference ids)
        ) references
      );

  mkRepository =
    {
      name,
      url,
      apiVersion ? 1,
      baseContractVersion ? 1,
      modules,
    }:
    let
      identifiers = if builtins.isAttrs modules then builtins.attrNames modules else [ ];
      errors =
        lib.optional (
          !(patterns.isRepositoryName name)
        ) "repository name must match ${patterns.repositoryName}"
        ++ lib.optional (
          !(builtins.isString url) || lib.trim url == ""
        ) "repository url must be a non-empty string"
        ++ lib.optional (
          apiVersion != supportedApiVersion
        ) "apiVersion ${toString apiVersion} is not supported by this engine"
        ++ lib.optional (
          baseContractVersion != supportedBaseContractVersion
        ) "baseContractVersion ${toString baseContractVersion} is not supported by this engine"
        ++ lib.optional (!(builtins.isAttrs modules)) "modules must be an attribute set"
        ++ lib.concatMap (
          moduleId:
          lib.optional (
            !(patterns.isModuleId moduleId)
          ) "repository ${name}: module key ${moduleId} must match ${patterns.moduleId}"
          ++ validateModule {
            inherit name moduleId;
            module = modules.${moduleId};
          }
          ++ validateLocalReferences {
            inherit name modules moduleId;
          }
        ) identifiers
        ++ lib.optional (builtins.length identifiers != builtins.length (lib.unique identifiers)) (
          "repository ${name}: duplicate module ID"
        );
    in
    if errors != [ ] then
      throw ("mkRepository ${name} failed:\n" + lib.concatStringsSep "\n" errors)
    else
      {
        inherit
          name
          url
          apiVersion
          baseContractVersion
          modules
          ;
      };

  validateRepositorySet =
    repositories:
    let
      names = map (repository: repository.name) repositories;
      duplicates = builtins.filter (
        name: builtins.length (builtins.filter (other: other == name) names) > 1
      ) names;
    in
    if duplicates == [ ] then
      repositories
    else
      throw ("duplicate repository name " + lib.head duplicates);
in
{
  inherit
    supportedApiVersion
    supportedBaseContractVersion
    mkRepository
    validateRepositorySet
    ;
}
