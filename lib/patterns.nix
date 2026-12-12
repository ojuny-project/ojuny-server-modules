{
  lib,
}:
rec {
  repositoryName = "[a-z][a-z0-9_-]*";
  moduleId = "[a-z][a-z0-9-]*";
  optionPath = "[a-z][a-z0-9_]*(\\.[a-z][a-z0-9_]*)*";
  optionPathSegment = "[a-z][a-z0-9_]*";
  instanceName = "[a-z][a-z0-9_]*";
  factoryName = "[A-Za-z_][A-Za-z0-9_']*";
  reference = "([a-z][a-z0-9_-]*:)?[a-z][a-z0-9-]*";
  referenceWithRepository = "([a-z][a-z0-9_-]*):([a-z][a-z0-9-]*)";

  matches = pattern: value: builtins.isString value && builtins.match pattern value != null;

  isRepositoryName = matches repositoryName;
  isModuleId = matches moduleId;
  isOptionPath = matches optionPath;
  isInstanceName = matches instanceName;
  isFactoryName = matches factoryName;
  isReference = matches reference;

  isReferenceWithRepository = value: builtins.isString value && builtins.match referenceWithRepository value != null;

  referenceRepository =
    value:
    let
      parsed = builtins.match referenceWithRepository value;
    in
    if parsed == null then null else builtins.elemAt parsed 0;

  referenceId =
    value:
    let
      parsed = builtins.match referenceWithRepository value;
    in
    if parsed == null then value else builtins.elemAt parsed 1;

  isQualifiedReference = value: isReferenceWithRepository value;
}
