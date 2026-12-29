{
  self,
  inputs,
  lib,
  ...
}:
let
  mkRepositoryModule = import ../lib/mk-repository.nix { inherit lib; };
  metadataLibrary = import ../lib/metadata.nix { inherit lib; };
  manifestLibrary = import ./manifest.nix { inherit lib; };

  flakeLock =
    if builtins.pathExists (self.outPath + "/flake.lock") then
      builtins.fromJSON (builtins.readFile (self.outPath + "/flake.lock"))
    else
      { nodes = { }; };

  flakeLockRoot = flakeLock.nodes.${flakeLock.root or "root"} or { };

  lockedInput =
    inputName:
    let
      mapped = flakeLockRoot.inputs.${inputName} or null;
      nodeKey = if builtins.isString mapped then mapped else inputName;
      node = flakeLock.nodes.${nodeKey} or { };
    in
    node.locked or { };

  lockedUrlFor =
    value: locked:
    if locked ? url then
      locked.url
    else if locked ? path then
      toString locked.path
    else if
      builtins.isString (locked.type or null)
      && builtins.elem locked.type [
        "github"
        "gitlab"
        "sourcehut"
      ]
      && builtins.isString (locked.owner or null)
      && builtins.isString (locked.repo or null)
    then
      let
        host = lib.optionalString (locked ? host) "?host=${locked.host}";
      in
      "${locked.type}:${locked.owner}/${locked.repo}${host}"
    else
      toString (value.outPath or "");

  discoverInput =
    inputName: value:
    let
      repositories =
        if builtins.isAttrs value && builtins.hasAttr "serverModules" value then
          value.serverModules.repository or { }
        else
          { };
      locked = lockedInput inputName;
      lockedUrl = lockedUrlFor value locked;
      rev = locked.rev or (if locked ? narHash then locked.narHash else "local");
      buildRepository =
        name: repository:
        let
          validated = mkRepositoryModule.mkRepository {
            inherit (repository)
              name
              url
              apiVersion
              baseContractVersion
              modules
              ;
          };
        in
        validated
        // {
          inherit inputName lockedUrl rev;
          input = inputName;
          path = value.outPath;
        };
    in
    lib.mapAttrsToList buildRepository repositories;

  discovered = mkRepositoryModule.validateRepositorySet (
    lib.concatLists (lib.mapAttrsToList discoverInput (removeAttrs inputs [ "self" ]))
  );

  repositoryNames = map (repository: repository.name) discovered;

  modules = lib.concatMap (
    repository:
    map (moduleId: {
      repo = repository.name;
      module = repository.modules.${moduleId};
    }) (builtins.attrNames repository.modules)
  ) discovered;

  installedPageDirectory = self.outPath + "/modules/00-modules";

  installedPages =
    let
      entries =
        if builtins.pathExists installedPageDirectory then builtins.readDir installedPageDirectory else { };
      files = builtins.attrNames (
        lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".nix" name) entries
      );
      parse =
        file:
        let
          contents = builtins.readFile (installedPageDirectory + "/${file}");
          firstLine = lib.head (lib.splitString "\n" contents);
          parsed = builtins.match "# @server-module repo=([^ ]+) input=([^ ]+) id=([^ ]+) rev=([^ ]+) backendVersion=([0-9]+)" firstLine;
        in
        if parsed == null then
          null
        else
          {
            moduleName = "server-" + lib.removeSuffix ".nix" file;
            file = "modules/00-modules/${file}";
            repo = builtins.elemAt parsed 0;
            input = builtins.elemAt parsed 1;
            id = builtins.elemAt parsed 2;
            rev = builtins.elemAt parsed 3;
            backendVersion = lib.toInt (builtins.elemAt parsed 4);
          };
    in
    builtins.filter (page: page != null) (map parse files);
in
{
  flake.nixosModules.server-modules-engine =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.ojuny.servermodules;
      nixosModules = self.modules.nixos or { };
      serverHost =
        let
          hostName = lib.attrByPath [ "networking" "hostName" ] null config;
          domain = lib.attrByPath [ "ojuny" "domain" ] null config;
        in
        if builtins.isString hostName && hostName != "" && builtins.isString domain && domain != "" then
          "${hostName}.${domain}"
        else
          "ojuny.lan";
      repositoryConfig =
        name:
        cfg.repositories.${name} or {
          enable = false;
          prio = 0;
        };
      manifestRepositories = map (repository: {
        inherit (repository)
          name
          input
          url
          lockedUrl
          rev
          path
          ;
        enabled = (repositoryConfig repository.name).enable;
        prio = (repositoryConfig repository.name).prio;
      }) discovered;
      manifest = manifestLibrary.mkManifest {
        apiVersion = mkRepositoryModule.supportedApiVersion;
        baseContractVersion = mkRepositoryModule.supportedBaseContractVersion;
        duplicatePolicy = cfg.duplicatePolicy;
        inherit serverHost;
        repositories = manifestRepositories;
        inherit modules;
      };
      gatedPages = builtins.filter (page: builtins.hasAttr page.moduleName nixosModules) installedPages;

      moduleForPage =
        page:
        let
          matches = builtins.filter (entry: entry.repo == page.repo && entry.module.id == page.id) modules;
        in
        if matches == [ ] then null else (builtins.head matches).module;

      splitReference =
        defaultRepo: reference:
        let
          parts = lib.splitString ":" reference;
        in
        if builtins.length parts == 2 then
          {
            repo = builtins.elemAt parts 0;
            id = builtins.elemAt parts 1;
          }
        else
          {
            repo = defaultRepo;
            id = reference;
          };

      dependencyAssertions = lib.concatMap (
        page:
        let
          module = moduleForPage page;
          groups =
            if module == null then [ ] else metadataLibrary.dependencyGroups (module.dependencies or [ ]);
        in
        if module == null then
          [ ]
        else
          map (
            group:
            let
              targets = map (reference: splitReference page.repo reference) group;
              satisfied = lib.any (
                target:
                lib.any (candidate: candidate.repo == target.repo && candidate.id == target.id) installedPages
              ) targets;
              names = map (target: "${target.repo}:${target.id}") targets;
            in
            {
              assertion = satisfied;
              message =
                if builtins.length names == 1 then
                  "server modules: ${page.file} is missing dependency page ${builtins.head names}"
                else
                  "server modules: ${page.file} needs one of these dependency pages: ${lib.concatStringsSep ", " names}";
            }
          ) groups
      ) installedPages;
    in
    {
      options.ojuny.servermodules = {
        enable = lib.mkEnableOption "server modules installed from module repositories";
        repositories = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                enable = lib.mkEnableOption "this module repository";
                prio = lib.mkOption {
                  type = lib.types.int;
                  default = 0;
                  description = "Duplicate resolution priority. The higher number wins.";
                };
              };
            }
          );
          default = { };
          description = "Per-repository enablement and priority.";
        };
        duplicatePolicy = lib.mkOption {
          type = lib.types.enum [
            "priority"
            "prefix"
          ];
          default = "priority";
          description = "How duplicate service IDs are resolved.";
        };
      };

      imports = map (page: nixosModules.${page.moduleName}) gatedPages;

      config = {
        assertions = [
          {
            assertion = builtins.length repositoryNames == builtins.length (lib.unique repositoryNames);
            message = "server modules: duplicate repository name in ${lib.concatStringsSep ", " repositoryNames}";
          }
        ]
        ++ map (page: {
          assertion = builtins.elem page.repo repositoryNames && builtins.hasAttr page.input inputs;
          message = "server modules: ${page.file} is orphaned because repository ${page.repo} or input ${page.input} is missing. Run: server-modules remove ${page.repo}:${page.id}";
        }) installedPages
        ++ dependencyAssertions;

        environment.etc."ojuny/server-modules/inputs.json".source = lib.mkIf cfg.enable (
          pkgs.writeText "server-modules-inputs.json" (manifestLibrary.toJSON manifest)
        );
      };
    };
}
