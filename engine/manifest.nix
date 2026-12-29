{
  lib,
}:
let
  repositoryRecord = repository: {
    name = repository.name;
    input = repository.input;
    declaredUrl = repository.url;
    lockedUrl = repository.lockedUrl;
    rev = repository.rev;
    path = "${repository.path}";
    enabled = repository.enabled;
    prio = repository.prio;
  };

  moduleRecord =
    { repo, module }:
    {
      inherit repo;
      inherit (module)
        id
        name
        description
        version
        backendVersion
        kind
        requiresRepositories
        ;
      dependencies = module.dependencies or [ ];
      integration = module.integration or [ ];
      services = module.services or [ ];
    }
    // (
      if module.kind == "meta" then
        {
          members = module.members;
        }
      else
        {
          factory = module.factory;
          optionPath = module.optionPath;
          page = "${module.page}";
          reusable = module.reusable;
          defaultInstance = module.defaultInstance;
        }
    );
in
{
  mkManifest =
    {
      apiVersion,
      baseContractVersion,
      duplicatePolicy,
      serverHost ? "ojuny.lan",
      repositories,
      modules,
    }:
    {
      schemaVersion = 1;
      inherit
        apiVersion
        baseContractVersion
        duplicatePolicy
        serverHost
        ;
      repositories = map repositoryRecord repositories;
      modules = map moduleRecord modules;
    };

  toJSON = manifest: builtins.toJSON manifest;
}
