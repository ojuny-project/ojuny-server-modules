# Publishing a module

This guide covers the repository layout, module creation, catalogue generation,
version bumps and the CI gates. The authoritative field reference is
`docs/module-contract.md`.

## Repository layout

```text
<repository>/
  flake.nix
  flake.lock
  CATALOGUE.md
  docs/
    module-contract.md
    publishing.md
    versioning.md
  scripts/
    gen-catalogue.py
    check-modules.py
  lib/
    mk-repository.nix
    metadata.nix
    patterns.nix
    factories.nix
  engine/
    server-modules.nix
    manifest.nix
  factories/
    <id>.nix
  modules/
    <id>/
      metadata.json
      README.md
      page.nix
  templates/
    service/
    reusable/
    meta/
```

- `lib/mk-repository.nix` validates the repository output.
- `lib/metadata.nix` parses and validates every `metadata.json` and resolves
  the page path.
- `factories/<id>.nix` is the backend factory source.
- `modules/<id>/page.nix` is the frontend template.
- `modules/<id>/metadata.json` is the machine-readable contract.
- `modules/<id>/README.md` is the human documentation.

The repository flake parses every `modules/*/metadata.json`, resolves each page
to a path under `modules/<id>/page.nix`, exports every `factories/*.nix` as
`lib.<factory>`, and registers `serverModules.repository.<name>`.

## Create a module

```console
server-modules new service <id> --repo <path>
server-modules new reusable <id> --repo <path>
server-modules new meta <id> --repo <path>
```

The command validates the ID, checks the target repository layout and refuses an
existing module. It copies the matching template and runs the catalogue
generator. It writes:

- `modules/<id>/metadata.json`;
- `modules/<id>/README.md`;
- `modules/<id>/page.nix` for a service or reusable module;
- `factories/<id>.nix` for a service or reusable module;
- a regenerated `CATALOGUE.md`.

### Template placeholders

Templates use two kinds of placeholder:

- `<id>`, `<name>`, `<description>`, `<factory>`, `<optionPath>`, `<repo>` and
  `<member>` are replaced by `server-modules new` in `metadata.json`,
  `README.md` and `factories/<id>.nix`.
- `@input@`, `@repo@`, `@id@`, `@rev@`, `@backendVersion@`, `@factory@`,
  `@moduleName@`, `@name@`, `@optionRoot@`, `@optionPath@` and `@instance@`
  stay in `page.nix` and are rendered by `server-modules install`.

Do not replace the page tokens while creating a module. They describe the
installed instance, not the repository source.

The shipped templates are `templates/service`, `templates/reusable` and
`templates/meta`. The meta template has no page and no factory.

## Write the module

1. Fill in every metadata field.
2. Write the README sections: purpose, required repositories, dependencies,
   install and enable steps, ports and DNS, data paths, secrets, removal and
   limits.
3. Implement the factory under `factories/<id>.nix`.
4. Keep the page structure from the template.

A complete service example:

`modules/example/metadata.json`:

```json
{
  "schemaVersion": 1,
  "id": "example",
  "name": "Example",
  "description": "Example service for the publishing guide.",
  "version": 1,
  "backendVersion": 1,
  "kind": "service",
  "factory": "mkExample",
  "optionPath": "example",
  "page": "modules/example/page.nix",
  "dependencies": ["databases"],
  "integration": [],
  "requiresRepositories": ["ojuny-server-modules"],
  "reusable": false,
  "defaultInstance": null
}
```

`factories/example.nix`:

```nix
{ instance ? null, name ? null, optionPath ? null }:
if instance != null then
  throw "mkExample: instance must be null for a service module"
else
{ config, lib, ... }:
let
  resolvedName = if name != null then name else "example";
  resolvedOptionPath = if optionPath != null then optionPath else "example";
in
{
  options.ojuny.${resolvedOptionPath} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable Example.";
    };
  };

  config = {
    ojuny.services.${resolvedName} = {
      enable = true;
      displayName = "Example";
      description = "Example service for the publishing guide.";
      port = 4321;
      protocol = "http";
      hostName = "example";
      expose = "proxy";
      dashboard.category = "Services";
    };

    ojuny.${resolvedOptionPath}.enable = lib.mkDefault false;
  };
}
```

`modules/example/page.nix` is the service template with its tokens unchanged.

`modules/example/README.md` documents the service with the sections above.

## Generate the catalogue

```console
python3 scripts/gen-catalogue.py
```

The generator reads every `modules/*/metadata.json`, validates the schema, and
writes `CATALOGUE.md`. It fails when:

- a required field is missing;
- an ID does not match its directory;
- a description is empty or one word;
- a kind is not `service`, `reusable` or `meta`;
- a service module has no page or factory;
- a meta-module has no members;
- a module ID appears twice;
- the generated catalogue differs from the committed file.

The catalogue lists ID, name, kind, version, backend version, dependencies,
integration and required repositories. OR groups are rendered as
`any-of(provider-a, provider-b)`.

Run the freshness check in CI:

```console
python3 scripts/gen-catalogue.py --check
```

## Run the gates

```console
nix flake check
```

The flake exposes these checks:

| Check | Protects |
| --- | --- |
| `metadata-schema` | Metadata schema, field types, IDs, descriptions, kinds and local references. |
| `annotations` | `@option` annotations outside lists, apply nodes and function bodies. |
| `page-tokens` | Every page template contains every required token and no unknown token. |
| `page-header` | The provenance header format and field order. |
| `factory-signature` | The factory signature, `ojuny.services` registration, option paths and defaults. |
| `backup` | No `ojuny.backup` field or backup path. |
| `page-paths` | Relative page paths under `modules/<id>/page.nix`. |
| `dependencies` | Dependency, integration and member entries are valid and every local reference resolves. |
| `readme` | Every module has a README. |
| `catalogue` | `CATALOGUE.md` matches the generated output. |
| `mk-repository` | `lib.mkRepository` accepts a valid repository and rejects every invalid case. |
| `factory-behaviour` | Reusable factories reject a missing instance and service factories reject an instance. |
| `templates` | Service, reusable and meta templates render, validate and evaluate. |
| `manifest-schema` | The build-time manifest shape and store path context. |
| `engine-options` | The engine declares `ojuny.servermodules`. |

Every check has a matching reject check that runs the gate against a known bad
fixture in `tests/fixtures/`. A gate that does not fail on its fixture is a bug.

The standalone static checks are:

```console
python3 scripts/check-modules.py --root . annotations tokens header factories backup page-paths dependencies readme
```

## Add the repository to a server

1. Add the repository as a flake input on the base server.
2. Run `nix flake lock`.
3. Rebuild. The engine discovers the repository and writes
   `/etc/ojuny/server-modules/inputs.json`.
4. Enable the repository in the `server-modules` widget unless it is the
   canonical registry.
5. Install a module.

## Version bumps

- Bump `version` when the catalogue entry changes but the option shape does not.
- Bump `backendVersion` when an option name, type or default changes. Installed
  pages keep their recorded `backendVersion` and require `reinstall`.
- Bump the repository `apiVersion` only with an engine change that supports it.
- Bump `baseContractVersion` only when the repository requires a newer base
  option contract.

See `docs/versioning.md` for the decision table.

## Commit

Commit the metadata, page, factory, README, regenerated catalogue and any
template change together. A failed gate blocks the merge.
