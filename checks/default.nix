{
  pkgs,
  lib,
  self,
}:
let
  root = self.outPath;
  metadata = import ../lib/metadata.nix { inherit lib; };
  mkRepositoryLibrary = import ../lib/mk-repository.nix { inherit lib; };
  factoriesLibrary = import ../lib/factories.nix { inherit lib; };
  manifestLibrary = import ../engine/manifest.nix { inherit lib; };

  fixtures = ../tests/fixtures;

  pass =
    name: condition:
    pkgs.runCommand "check-${name}" { } (
      if condition then
        ''
          mkdir -p $out
          echo "${name} passed" > $out/result
        ''
      else
        throw "gate ${name} failed"
    );

  accepts = value: (builtins.tryEval (builtins.deepSeq value true)).success;
  rejects = value: !(builtins.tryEval (builtins.deepSeq value true)).success;

  validRepository = metadata.assertValid (metadata.load (fixtures + "/valid-repository"));

  serviceEntry = {
    name = "Example";
    hostName = "example";
    protocol = "http";
    port = 4321;
    expose = "proxy";
    authentication = "separate";
  };

  servicesValidationOk =
    let
      moduleWithServices = services: validRepository.modules.example // { inherit services; };
      validates =
        module:
        metadata.validateFields {
          source = "fixture-services";
          inherit module;
        } == [ ];
      rejectsServices =
        services:
        metadata.validateFields {
          source = "fixture-services";
          module = moduleWithServices services;
        } != [ ];
      reusableServices =
        moduleWithServices [
          (
            serviceEntry
            // {
              hostName = "{instance}";
            }
          )
        ]
        // {
          kind = "reusable";
          reusable = true;
          defaultInstance = "proxy1";
        };
    in
    validates (moduleWithServices [
      serviceEntry
      (
        serviceEntry
        // {
          name = "Local";
          hostName = null;
          protocol = "tcp";
          port = 0;
          expose = "local";
          authentication = "none";
        }
      )
    ])
    && validates reusableServices
    && validates (moduleWithServices [ (serviceEntry // { authentication = "integrated"; }) ])
    && rejectsServices "not-a-list"
    && rejectsServices [ (serviceEntry // { colour = "blue"; }) ]
    && rejectsServices [ (builtins.removeAttrs serviceEntry [ "port" ]) ]
    && rejectsServices [ (serviceEntry // { protocol = "ftp"; }) ]
    && rejectsServices [ (serviceEntry // { port = -1; }) ]
    && rejectsServices [ (serviceEntry // { port = "4321"; }) ]
    && rejectsServices [ (serviceEntry // { expose = "public"; }) ]
    && rejectsServices [ (serviceEntry // { authentication = "token"; }) ]
    && rejectsServices [ (serviceEntry // { hostName = 42; }) ]
    && rejectsServices [ (serviceEntry // { hostName = "{instance}"; }) ];

  dependencyValidationOk =
    let
      validatesDependencies =
        dependencies:
        metadata.validateFields {
          source = "fixture-dependencies";
          module = validRepository.modules.example // {
            inherit dependencies;
          };
        } == [ ];
      validatesIntegration =
        integration:
        metadata.validateFields {
          source = "fixture-integration";
          module = validRepository.modules.example // {
            inherit integration;
          };
        } == [ ];
      rejectsDependencies =
        dependencies:
        metadata.validateFields {
          source = "fixture-dependencies";
          module = validRepository.modules.example // {
            inherit dependencies;
          };
        } != [ ];
      rejectsIntegration =
        integration:
        metadata.validateFields {
          source = "fixture-integration";
          module = validRepository.modules.example // {
            inherit integration;
          };
        } != [ ];
    in
    validatesDependencies [ "media" ]
    && validatesDependencies [ { anyOf = [ "media" ]; } ]
    && validatesIntegration [
      "media"
      {
        anyOf = [
          "other-repo:garage"
          "other-repo:rustfs"
        ];
      }
    ]
    && rejectsDependencies "not-a-list"
    && rejectsDependencies [ 42 ]
    && rejectsDependencies [ { anyOf = [ ]; } ]
    && rejectsDependencies [
      {
        anyOf = [
          "media"
          "media"
        ];
      }
    ]
    && rejectsDependencies [
      {
        anyOf = [ "media" ];
        colour = "red";
      }
    ]
    && rejectsDependencies [ { anyOf = "media"; } ]
    && rejectsDependencies [ { anyOf = [ 42 ]; } ]
    && rejectsIntegration [ { anyOf = [ ]; } ];

  valid = mkRepositoryLibrary.mkRepository {
    name = "fixture";
    url = "github:example/fixture";
    apiVersion = 1;
    baseContractVersion = 1;
    modules = validRepository.modules;
  };

  repositoryWith =
    overrides:
    mkRepositoryLibrary.mkRepository (
      {
        name = "fixture";
        url = "github:example/fixture";
        apiVersion = 1;
        baseContractVersion = 1;
        modules = validRepository.modules;
      }
      // overrides
    );

  modulesWith =
    moduleId: overrides:
    validRepository.modules // { ${moduleId} = validRepository.modules.${moduleId} // overrides; };

  withoutField =
    moduleId: field:
    validRepository.modules
    // {
      ${moduleId} = builtins.removeAttrs validRepository.modules.${moduleId} [ field ];
    };

  pythonCheck =
    name: checkNames: target:
    pkgs.runCommand "check-${name}" { nativeBuildInputs = [ pkgs.python3 ]; } ''
      python3 ${../scripts/check-modules.py} --root ${target} ${lib.escapeShellArgs checkNames}
      mkdir -p $out
      echo "${name} passed" > $out/result
    '';

  pythonRejects =
    name: checkNames: target:
    pkgs.runCommand "check-${name}-rejects" { nativeBuildInputs = [ pkgs.python3 ]; } ''
      if python3 ${../scripts/check-modules.py} --root ${target} ${lib.escapeShellArgs checkNames}; then
        echo "gate ${name}: expected ${target} to fail" >&2
        exit 1
      fi
      mkdir -p $out
      echo "${name} rejected the bad fixture" > $out/result
    '';

  catalogueRejects =
    target:
    pkgs.runCommand "check-catalogue-rejects" { nativeBuildInputs = [ pkgs.python3 ]; } ''
      if python3 ${../scripts/gen-catalogue.py} --root ${target} --check; then
        echo "gate catalogue: expected a stale catalogue to fail" >&2
        exit 1
      fi
      mkdir -p $out
      echo "catalogue rejected the stale fixture" > $out/result
    '';

  badMetadataCases = [
    {
      directory = "missing-field";
      expect = "name";
    }
    {
      directory = "description";
      expect = "description";
    }
    {
      directory = "kind";
      expect = "kind";
    }
    {
      directory = "page";
      expect = "page";
    }
    {
      directory = "meta-members";
      expect = "members";
    }
    {
      directory = "reusable";
      expect = "reusable";
    }
    {
      directory = "unknown";
      expect = "unknown field";
    }
    {
      directory = "id-mismatch";
      expect = "id must equal the directory name";
    }
    {
      directory = "type";
      expect = "version";
    }
  ];

  badMetadataRejected = builtins.all (
    case:
    let
      loaded = metadata.loadModule {
        root = fixtures + "/bad-metadata";
        inherit (case) directory;
      };
    in
    builtins.any (error: lib.hasInfix case.expect error) loaded.errors
  ) badMetadataCases;

  badDependencyRejected =
    builtins.any (error: lib.hasInfix "does not resolve" error)
      (metadata.load (fixtures + "/bad-dependencies")).errors;

  tokenValues = {
    "@input@" = "fixture";
    "@repo@" = "fixture";
    "@id@" = "example";
    "@rev@" = "0123456789abcdef";
    "@backendVersion@" = "1";
    "@factory@" = "mkExample";
    "@moduleName@" = "server-example";
    "@name@" = "example";
    "@optionRoot@" = "example";
    "@optionPath@" = "example";
    "@instance@" = "null";
  };

  templateValues = {
    "<repo>" = "fixture";
    "<id>" = "example";
    "<name>" = "Example";
    "<description>" = "Example service rendered from the template.";
    "<factory>" = "mkExample";
    "<optionPath>" = "example";
    "<member>" = "example-member";
  };

  substitute =
    values: text: builtins.replaceStrings (builtins.attrNames values) (builtins.attrValues values) text;

  renderTemplate = path: substitute templateValues (builtins.readFile path);

  renderedServiceMetadata = builtins.fromJSON (renderTemplate ../templates/service/metadata.json);
  renderedReusableMetadata = builtins.fromJSON (renderTemplate ../templates/reusable/metadata.json);
  renderedMetaMetadata = builtins.fromJSON (renderTemplate ../templates/meta/metadata.json);

  metadataFieldsOk =
    module: pageKind:
    metadata.validateFields {
      source = "template";
      inherit module pageKind;
    } == [ ];

  stubFactory =
    {
      instance ? null,
      name ? null,
      optionPath ? null,
    }:
    {
      config = { };
    };

  stubInputs = {
    fixture.lib.mkExample = stubFactory;
  };

  pageFile =
    kind: instance: instanceToken:
    pkgs.writeText "template-${kind}-page.nix" (
      substitute (
        tokenValues
        // {
          "@instance@" = instanceToken;
          "@name@" = instance;
          "@optionPath@" = instance;
        }
      ) (renderTemplate (../templates + "/${kind}/page.nix"))
    );

  evaluatedPage =
    kind: instance: instanceToken:
    builtins.deepSeq (import (pageFile kind instance instanceToken) {
      inputs = stubInputs;
    }) true;

  serviceFactory = import (
    pkgs.writeText "template-service-factory.nix" (renderTemplate ../templates/service/factory.nix)
  );

  reusableFactory = import (
    pkgs.writeText "template-reusable-factory.nix" (renderTemplate ../templates/reusable/factory.nix)
  );

  serviceModule = serviceFactory {
    name = "example";
    optionPath = "example";
    instance = null;
  };

  reusableModule = reusableFactory {
    name = "example_proxy1";
    optionPath = "example";
    instance = "proxy1";
  };

  factoryBehaviour =
    let
      repositoryModules = (metadata.load root).modules;
    in
    builtins.all (
      moduleId:
      let
        module = repositoryModules.${moduleId};
        factory = (factoriesLibrary { inherit root; }).${module.factory} or null;
      in
      if module.kind == "meta" then
        true
      else if factory == null then
        false
      else if module.kind == "reusable" then
        rejects (factory {
          instance = null;
        })
        && accepts (factory {
          instance = "proxy1";
        })
        && accepts (factory {
          name = "fixture_${moduleId}_proxy1";
          optionPath = "fixture_${moduleId}";
          instance = "proxy1";
        })
      else
        rejects (factory {
          instance = "proxy1";
        })
        && accepts (factory {
          name = "fixture_${moduleId}";
          optionPath = "fixture_${moduleId}";
        })
    ) (builtins.attrNames repositoryModules);

  manifest = manifestLibrary.mkManifest {
    apiVersion = 1;
    baseContractVersion = 1;
    duplicatePolicy = "priority";
    serverHost = "fixture.lan";
    repositories = [
      {
        name = "fixture";
        input = "fixture";
        url = "github:example/fixture";
        lockedUrl = "github:example/fixture";
        rev = "0123456789abcdef";
        path = fixtures + "/valid-repository";
        enabled = true;
        prio = 0;
      }
    ];
    modules = map (moduleId: {
      repo = "fixture";
      module = validRepository.modules.${moduleId};
    }) (builtins.attrNames validRepository.modules);
  };

  manifestString = builtins.toJSON manifest;

  anyOfDependencies = [
    {
      anyOf = [
        "media"
        "example"
      ];
    }
  ];

  manifestAnyOf = manifestLibrary.mkManifest {
    apiVersion = 1;
    baseContractVersion = 1;
    duplicatePolicy = "priority";
    serverHost = "fixture.lan";
    repositories = manifest.repositories;
    modules = [
      {
        repo = "fixture";
        module = validRepository.modules.example // {
          dependencies = anyOfDependencies;
          integration = [ "media" ];
        };
      }
    ];
  };

  manifestAnyOfOk =
    let
      record = builtins.head manifestAnyOf.modules;
    in
    record.dependencies == anyOfDependencies && record.integration == [ "media" ];

  isStorePath = value: builtins.isString value && lib.hasPrefix builtins.storeDir value;

  manifestOk =
    manifest.schemaVersion == 1
    && manifest.apiVersion == 1
    && manifest.baseContractVersion == 1
    && manifest.duplicatePolicy == "priority"
    && manifest.serverHost == "fixture.lan"
    && builtins.length manifest.repositories == 1
    && builtins.all (
      repository:
      builtins.all (field: builtins.hasAttr field repository) [
        "name"
        "input"
        "declaredUrl"
        "lockedUrl"
        "rev"
        "path"
        "enabled"
        "prio"
      ]
      && lib.isBool repository.enabled
      && lib.isInt repository.prio
    ) manifest.repositories
    && builtins.all (
      module:
      builtins.all (field: builtins.hasAttr field module) [
        "repo"
        "id"
        "name"
        "description"
        "version"
        "backendVersion"
        "kind"
        "dependencies"
        "integration"
        "requiresRepositories"
        "services"
      ]
      && builtins.isList module.integration
      && builtins.isList module.services
      && (
        if module.kind == "meta" then
          builtins.hasAttr "members" module && builtins.isList module.members && module.services == [ ]
        else
          builtins.hasAttr "factory" module
          && builtins.hasAttr "optionPath" module
          && builtins.hasAttr "page" module
          && builtins.hasAttr "reusable" module
          && builtins.hasAttr "defaultInstance" module
          && isStorePath module.page
      )
    ) manifest.modules
    &&
      builtins.length (
        (builtins.head (builtins.filter (module: module.id == "example") manifest.modules)).services
      ) == 1
    &&
      (builtins.head (builtins.filter (module: module.id == "example") manifest.modules)).services
      == [ serviceEntry ]
    && builtins.getContext manifestString != { };

  optionHost =
    { lib, ... }:
    {
      options.assertions = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      options.environment.etc = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options.source = lib.mkOption {
              type = lib.types.nullOr lib.types.path;
              default = null;
            };
          }
        );
        default = { };
      };
    };

  engine = lib.evalModules {
    modules = [
      self.nixosModules.server-modules-engine
      optionHost
    ];
    specialArgs = { inherit pkgs; };
  };

  engineOptions = engine.options.ojuny.servermodules;

  fixtureRepository =
    name: url:
    mkRepositoryLibrary.mkRepository {
      inherit name url;
      apiVersion = 1;
      baseContractVersion = 1;
      modules = validRepository.modules;
    };

  lockedUrlEngine = lib.evalModules {
    modules = [
      (import ../engine/server-modules.nix {
        self = {
          outPath = root;
          modules.nixos = { };
        };
        inputs = {
          flake-parts = {
            outPath = fixtures + "/valid-repository";
            serverModules.repository.fixture-parts = fixtureRepository "fixture-parts" "github:hercules-ci/flake-parts";
          };
          nixpkgs = {
            outPath = fixtures + "/valid-repository";
            serverModules.repository.fixture-nixpkgs = fixtureRepository "fixture-nixpkgs" "github:NixOS/nixpkgs";
          };
        };
        inherit lib;
      }).flake.nixosModules.server-modules-engine
      optionHost
      { ojuny.servermodules.enable = true; }
    ];
    specialArgs = { inherit pkgs; };
  };

  lockedUrlManifestSource =
    lockedUrlEngine.config.environment.etc."ojuny/server-modules/inputs.json".source;
in
{
  metadata-schema = pass "metadata-schema" (
    validRepository.errors == [ ]
    && (metadata.load root).errors == [ ]
    && badMetadataRejected
    && badDependencyRejected
    && servicesValidationOk
    && dependencyValidationOk
  );

  annotations = pythonCheck "annotations" [ "annotations" ] root;
  annotations-reject = pythonRejects "annotations" [ "annotations" ] (fixtures + "/bad-annotations");

  page-tokens = pythonCheck "page-tokens" [ "tokens" ] root;
  page-tokens-reject = pythonRejects "page-tokens" [ "tokens" ] (fixtures + "/bad-tokens");

  page-header = pythonCheck "page-header" [ "header" ] root;
  page-header-reject = pythonRejects "page-header" [ "header" ] (fixtures + "/bad-header");

  factory-signature = pythonCheck "factory-signature" [ "factories" ] root;
  factory-signature-reject = pythonRejects "factory-signature" [ "factories" ] (
    fixtures + "/bad-factory"
  );
  factory-option-path-reject = pythonRejects "factory-option-path" [ "factories" ] (
    fixtures + "/bad-option-path"
  );

  backup = pythonCheck "backup" [ "backup" ] root;
  backup-reject = pythonRejects "backup" [ "backup" ] (fixtures + "/bad-backup");

  page-paths = pythonCheck "page-paths" [ "page-paths" ] root;
  page-paths-reject = pythonRejects "page-paths" [ "page-paths" ] (fixtures + "/bad-page-paths");

  dependencies = pythonCheck "dependencies" [ "dependencies" ] root;
  dependencies-reject = pythonRejects "dependencies" [ "dependencies" ] (
    fixtures + "/bad-dependencies"
  );

  readme = pythonCheck "readme" [ "readme" ] root;
  readme-reject = pythonRejects "readme" [ "readme" ] (fixtures + "/bad-readme");

  catalogue = pkgs.runCommand "check-catalogue" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    python3 ${../scripts/gen-catalogue.py} --root ${root} --check
    mkdir -p $out
    echo "catalogue is current" > $out/result
  '';

  catalogue-reject = catalogueRejects (fixtures + "/stale-catalogue");

  mk-repository = pass "mk-repository" (
    accepts valid
    && valid.modules.example.services == [ serviceEntry ]
    && rejects (repositoryWith {
      name = "Fixture";
    })
    && rejects (repositoryWith {
      url = "";
    })
    && rejects (repositoryWith {
      apiVersion = 2;
    })
    && rejects (repositoryWith {
      baseContractVersion = 2;
    })
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = withoutField "example" "factory";
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = withoutField "example" "page";
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = {
          example = validRepository.modules.example // {
            page = fixtures + "/outside/modules/example/page.nix";
          };
        };
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = modulesWith "example" { dependencies = [ ":example" ]; };
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = modulesWith "example" {
          dependencies = [ { anyOf = [ "missing-provider" ]; } ];
        };
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = modulesWith "example" {
          integration = [ { anyOf = [ "missing-provider" ]; } ];
        };
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = modulesWith "example" { requiresRepositories = [ "Not_A_Repo" ]; };
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = modulesWith "example" { services = [ (serviceEntry // { port = -1; }) ]; };
      }
    )
    && rejects (
      mkRepositoryLibrary.mkRepository {
        name = "fixture";
        url = "github:example/fixture";
        modules = modulesWith "example" { services = [ (serviceEntry // { colour = "blue"; }) ]; };
      }
    )
    && accepts (
      mkRepositoryLibrary.validateRepositorySet [
        valid
        (valid // { name = "second"; })
      ]
    )
    && rejects (
      mkRepositoryLibrary.validateRepositorySet [
        valid
        valid
      ]
    )
  );

  factory-behaviour = pass "factory-behaviour" factoryBehaviour;

  templates = pass "templates" (
    metadataFieldsOk renderedServiceMetadata "string"
    && metadataFieldsOk renderedReusableMetadata "string"
    && metadataFieldsOk renderedMetaMetadata "string"
    && evaluatedPage "service" "example" "null"
    && evaluatedPage "reusable" "example_proxy1" "\"proxy1\""
    && accepts serviceModule
    && accepts reusableModule
    && rejects (serviceFactory {
      instance = "proxy1";
    })
    && accepts (serviceFactory {
      name = "fixture_example";
      optionPath = "fixture_example";
    })
    && rejects (reusableFactory { })
    && accepts (reusableFactory {
      instance = "proxy1";
    })
  );

  manifest-schema = pass "manifest-schema" (manifestOk && manifestAnyOfOk);

  locked-url =
    pkgs.runCommand "check-locked-url"
      {
        nativeBuildInputs = [ pkgs.python3 ];
      }
      ''
        python3 - ${lockedUrlManifestSource} <<'PY'
        import json
        import sys

        manifest = json.load(open(sys.argv[1], encoding="utf-8"))
        assert manifest["serverHost"] == "ojuny.lan", f"fallback serverHost mismatch: {manifest['serverHost']}"
        for module in manifest["modules"]:
            assert isinstance(module["services"], list), f"{module['id']}: services must be a list"
        example = next(module for module in manifest["modules"] if module["id"] == "example")
        assert example["services"][0]["port"] == 4321, "example service metadata was not preserved"
        media = next(module for module in manifest["modules"] if module["id"] == "media")
        assert media["services"] == [], "meta module services must be an empty list"
        repositories = {item["name"]: item for item in manifest["repositories"]}
        expected = {
            "fixture-parts": "github:hercules-ci/flake-parts",
            "fixture-nixpkgs": "github:NixOS/nixpkgs",
        }
        for name, url in expected.items():
            assert repositories[name]["declaredUrl"] == url, f"{name}: fixture declaredUrl mismatch"
            locked = repositories[name]["lockedUrl"]
            assert locked == url, f"{name}: expected {url}, got {locked}"
            assert not locked.startswith("/nix/store/"), f"{name}: lockedUrl is a store path: {locked}"
        PY
        mkdir -p $out
        echo "locked-url passed" > $out/result
      '';

  engine-options = pass "engine-options" (
    engineOptions ? enable
    && engineOptions ? repositories
    && engineOptions ? duplicatePolicy
    && engineOptions.duplicatePolicy.default == "priority"
    && engineOptions.enable.default == false
  );
}
