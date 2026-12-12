{
  lib,
}:
let
  patterns = import ./patterns.nix { inherit lib; };

  schemaVersion = 1;
  kinds = [
    "service"
    "reusable"
    "meta"
  ];

  isPositiveInteger = value: builtins.isInt value && value >= 1;

  splitWords =
    value:
    builtins.filter (word: word != "") (
      map lib.trim (lib.splitString " " (lib.replaceStrings [ "\n" "\r" "\t" ] [ " " " " " " ] value))
    );

  hasDescription = value: builtins.isString value && builtins.length (splitWords value) > 1;

  expectedPage = id: "modules/${id}/page.nix";

  pageStringErrors =
    { source, id, page }:
    let
      fail = message: "${source}: ${message}";
    in
    lib.optional (!(builtins.isString page)) (fail "page must be a string")
    ++ lib.optional (builtins.isString page && page != expectedPage id) (
      fail "page must be ${expectedPage id}, got ${toString page}"
    );

  pagePathErrors =
    { source, id, page }:
    let
      fail = message: "${source}: ${message}";
      expectedSuffix = "/" + expectedPage id;
    in
    lib.optional (!(builtins.isPath page)) (fail "page must be a path")
    ++ lib.optional (
      builtins.isPath page && !(lib.hasSuffix expectedSuffix (toString page))
    ) (fail "page must live at modules/${id}/page.nix inside the repository");

  referenceErrors =
    { source, field, references }:
    let
      fail = message: "${source}: ${message}";
    in
    lib.optional (!(builtins.isList references)) (fail "${field} must be a list")
    ++ lib.optionals (builtins.isList references) (
      map (reference: fail "${field} entry ${toString reference} is not a module reference") (
        builtins.filter (reference: !(patterns.isReference reference)) references
      )
    );

  validateFields =
    {
      source,
      module,
      pageKind ? "path",
    }:
    let
      fail = message: "${source}: ${message}";
      kind = module.kind or null;
      id = module.id or null;
      allowedKeys =
        [
          "schemaVersion"
          "id"
          "name"
          "description"
          "version"
          "backendVersion"
          "kind"
          "dependencies"
          "requiresRepositories"
        ]
        ++ (if kind == "meta" then [ "members" ] else [ "factory" "optionPath" "page" "reusable" "defaultInstance" ]);
      unknownKeys = builtins.filter (key: !(builtins.elem key allowedKeys)) (builtins.attrNames module);
      pageErrors =
        if kind == "meta" then
          [ ]
        else if !(builtins.isString id) then
          [ (fail "id is required before the page can be checked") ]
        else if !(module ? page) then
          [ (fail "missing page") ]
        else if pageKind == "string" then
          pageStringErrors { inherit source id; page = module.page; }
        else
          pagePathErrors { inherit source id; page = module.page; };
      defaultInstanceErrors =
        if kind == "reusable" then
          lib.optional (!(module ? defaultInstance) || !(patterns.isInstanceName (module.defaultInstance or null))) (
            fail "defaultInstance must match ${patterns.instanceName} for a reusable module"
          )
        else
          lib.optional ((module.defaultInstance or null) != null) (fail "defaultInstance must be null");
    in
    lib.optional (!(module ? schemaVersion)) (fail "missing schemaVersion")
    ++ lib.optional (module.schemaVersion or null != schemaVersion) (fail "schemaVersion must be ${toString schemaVersion}")
    ++ lib.optional (!(builtins.isString id) || !(patterns.isModuleId id)) (fail "id must match ${patterns.moduleId}")
    ++ lib.optional (!(builtins.isString (module.name or null)) || lib.trim (module.name or "") == "") (fail "name must be a non-empty string")
    ++ lib.optional (!(hasDescription (module.description or null))) (fail "description must be more than one word")
    ++ lib.optional (!(isPositiveInteger (module.version or null))) (fail "version must be a positive integer")
    ++ lib.optional (!(isPositiveInteger (module.backendVersion or null))) (fail "backendVersion must be a positive integer")
    ++ lib.optional (!(builtins.isString kind) || !(builtins.elem kind kinds)) (fail "kind must be one of ${lib.concatStringsSep ", " kinds}")
    ++ map (key: fail "unknown field ${key}") unknownKeys
    ++ referenceErrors {
      inherit source;
      field = "dependencies";
      references = module.dependencies or null;
    }
    ++ referenceErrors {
      inherit source;
      field = "requiresRepositories";
      references = module.requiresRepositories or null;
    }
    ++ lib.optional (
      builtins.isList (module.requiresRepositories or null)
      && builtins.any (name: !(patterns.isRepositoryName name)) module.requiresRepositories
    ) (fail "requiresRepositories entries must match ${patterns.repositoryName}")
    ++ (
      if kind == "meta" then
        lib.optional (!(builtins.isList (module.members or null)) || module.members == [ ]) (
          fail "members must be a non-empty list"
        )
        ++ referenceErrors {
          inherit source;
          field = "members";
          references = module.members or null;
        }
      else
        lib.optional (
          !(builtins.isString (module.factory or null)) || !(patterns.isFactoryName (module.factory or null))
        ) (fail "factory must be a Nix attribute name")
        ++ lib.optional (
          !(builtins.isString (module.optionPath or null)) || !(patterns.isOptionPath (module.optionPath or null))
        ) (fail "optionPath must match ${patterns.optionPath}")
        ++ pageErrors
        ++ lib.optional (
          !(builtins.isBool (module.reusable or null)) || (module.reusable or false) != (kind == "reusable")
        ) (fail "reusable must be ${lib.boolToString (kind == "reusable")}")
        ++ defaultInstanceErrors
    );

  readMetadata =
    file:
    let
      parsed = builtins.tryEval (builtins.fromJSON (builtins.readFile file));
    in
    if !parsed.success then
      {
        value = null;
        errors = [ "${file}: invalid JSON" ];
      }
    else if !(builtins.isAttrs parsed.value) then
      {
        value = null;
        errors = [ "${file}: metadata must be a JSON object" ];
      }
    else
      {
        value = parsed.value;
        errors = [ ];
      };

  loadModule =
    { root, directory }:
    let
      source = "modules/${directory}/metadata.json";
      file = root + "/${source}";
      parsed = readMetadata file;
      module = parsed.value;
      metadataErrors = if module == null then [ ] else validateFields { inherit source; inherit module; pageKind = "string"; }
        ++ lib.optional (
          module != null && builtins.isString (module.id or null) && (module.id or null) != directory
        ) "${source}: id must equal the directory name";
      resolved =
        if module == null then
          null
        else if module.kind == "meta" then
          module
        else
          module
          // {
            page =
              if builtins.isString (module.page or null) then root + "/${module.page}" else root + "/missing";
          };
      pageErrors =
        if module == null || module.kind == "meta" || !(builtins.isString (module.page or null)) then
          [ ]
        else
          lib.optional (!(builtins.pathExists (root + "/${module.page}"))) "${source}: page file ${module.page} does not exist";
      readmeErrors = lib.optional (!(builtins.pathExists (root + "/modules/${directory}/README.md"))) (
        "modules/${directory}/README.md: file does not exist"
      );
      id =
        if module != null && builtins.isString (module.id or null) then
          module.id
        else
          directory;
      errors = parsed.errors ++ metadataErrors ++ pageErrors ++ readmeErrors;
    in
    {
      inherit directory id resolved errors;
    };

  resolveLocalReferences =
    { modules, module }:
    let
      ids = builtins.attrNames modules;
      referencesFor =
        field:
        if builtins.isList (module.${field} or null) then module.${field} else [ ];
      resolve =
        field:
        map (reference: "${field} entry ${toString reference} does not resolve in this repository") (
          builtins.filter (
            reference:
            builtins.isString reference
            && patterns.referenceRepository reference == null
            && !(builtins.elem reference ids)
          ) (referencesFor field)
        );
    in
    resolve "dependencies" ++ resolve "members";

  load =
    root:
    let
      modulesDirectory = root + "/modules";
      entries =
        if builtins.pathExists modulesDirectory then
          builtins.readDir modulesDirectory
        else
          { };
      directories = builtins.attrNames (
        lib.filterAttrs (name: type: type == "directory" && patterns.isModuleId name) entries
      );
      loaded = map (directory: loadModule { inherit root directory; }) directories;
      moduleList = builtins.filter (entry: builtins.isAttrs entry.resolved) loaded;
      ids = map (entry: entry.id) moduleList;
      duplicateIds = builtins.filter (id: builtins.length (builtins.filter (other: other == id) ids) > 1) ids;
      modules = builtins.listToAttrs (
        map (entry: {
          name = entry.id;
          value = entry.resolved;
        }) moduleList
      );
      resolutionErrors = lib.concatMap (entry: resolveLocalReferences { inherit modules; module = entry.resolved; }) moduleList;
    in
    {
      inherit modules;
      errors =
        lib.concatMap (entry: entry.errors) loaded
        ++ lib.optional (duplicateIds != [ ]) "duplicate module ID ${lib.head duplicateIds}"
        ++ resolutionErrors;
      inherit directories;
    };

  assertValid =
    result:
    if result.errors == [ ] then
      result
    else
      throw ("module repository contract errors:\n" + lib.concatStringsSep "\n" result.errors);
in
{
  inherit
    schemaVersion
    kinds
    expectedPage
    validateFields
    loadModule
    load
    assertValid
    ;
}
