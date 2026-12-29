# Contract freeze checklist

The shared contracts are frozen for phase 1. The normative definitions are in
`ojuny-modular-server/docs/design/`. This checklist records the owner and the
gate for each contract. No frozen value changed while building the module
repository foundation.

| Contract | Owner | Design reference | Gate | Status |
| --- | --- | --- | --- | --- |
| Repository output shape | A | `02-module-system.md` | `lib.mkRepository` acceptance and rejection cases in `checks/default.nix` (`mk-repository`) | Frozen |
| Repository name and URL rules | A | `02-module-system.md` | `mk-repository` check: name grammar, non-empty URL, duplicate declared name | Frozen |
| Metadata schema and field types | A | `03-module-authoring.md` | `metadata-schema` check and `scripts/gen-catalogue.py` validation | Frozen |
| Page token list | A | `03-module-authoring.md` | `page-tokens` check and `templates` check | Frozen |
| Page header format | A | `03-module-authoring.md` | `page-header` check and the rendered page header in `templates` | Frozen |
| Factory signature and option-path rules | A | `03-module-authoring.md` | `factory-signature`, `factory-behaviour` and `templates` checks | Frozen |
| Manifest schema | A | `02-module-system.md`, `04-catalogue-cli.md` | `manifest-schema` check | Frozen |
| CLI command set and JSON output | C | `04-catalogue-cli.md` | CLI command and JSON tests | Owned by C |
| Widget binding and descriptor | E, F | `05-settings-widget.md` | Widget descriptor tests | Owned by E and F |
| Lifecycle and orphaned pages | B, G | `06-lifecycle-security.md` | Fixture lifecycle tests | Owned by B and G |
| Version rules | A, C | `02-module-system.md`, `03-module-authoring.md` | `metadata-schema`, `engine-options` and CLI version tests | Frozen for A, CLI part owned by C |
| Test gate list | G | `07-testing-gates.md` | Cross-repository gate report | Owned by G |

## Frozen values

- Option path: `ojuny.servermodules`.
- Configuration shape: `enable`, `repositories.<name>.enable`,
  `repositories.<name>.prio`, `duplicatePolicy`.
- Duplicate policies: `priority`, `prefix`. Default: `priority`.
- Canonical repository name: `ojuny-server-modules`.
- Manifest path: `/etc/ojuny/server-modules/inputs.json`.
- Module page target: `modules/00-modules/<name>.nix`.
- Installed module name: `server-<name>`.
- Page tokens: `@input@`, `@repo@`, `@id@`, `@rev@`, `@backendVersion@`,
  `@factory@`, `@moduleName@`, `@name@`, `@optionRoot@`, `@optionPath@`,
  `@instance@`.
- Factory signature: `{ instance ? null, name ? null, optionPath ? null }`.
- Option path grammar: `[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)*`.
- Repository name grammar: `[a-z][a-z0-9_-]*`.
- Option-path prefix normalization: repository hyphens become underscores.
- Instance name grammar: `[a-z][a-z0-9_]*`.
- Module ID grammar: `[a-z][a-z0-9-]*`.
- Meta-module member syntax: local ID or `<repo>:<id>`.
- Page provenance marker: `@server-module`.

## Implementation notes

Two implementation details make the frozen values usable and do not change
them:

- `lib.mkRepository` requires the page path to end in
  `/modules/<id>/page.nix` and to sit next to a `metadata.json` that names the
  same module ID. This rejects a page outside the repository layout without
  adding a root argument to the frozen helper signature.
- A factory receives the root option path through the `optionPath` parameter
  and declares `options.ojuny.${resolvedOptionPath}` so prefix mode can change
  the root. Nested attributes stay explicit. The instance segment is the only
  dynamic segment a reusable factory needs.

## Change procedure

1. Update the owning design document.
2. Update `docs/plan/03-contract-freeze.md`.
3. Update the implementation plan task that produces or consumes the contract.
4. Update the matching gate.
5. Notify every subagent that consumes the contract.
