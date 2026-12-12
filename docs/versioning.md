# Versioning

Three versions have separate jobs. A fourth version, `schemaVersion`, versions
the metadata file shape and is not a compatibility contract for installed pages.

## `apiVersion`

`apiVersion` is the repository output schema version.

- The engine supports one version per release. The current value is `1`.
- Every repository declares it in `serverModules.repository.<name>`.
- A repository with an unsupported `apiVersion` fails evaluation with a clear
  error. No page from it can be installed.
- Change it only together with an engine change, a design document update and a
  matching gate.

## `baseContractVersion`

`baseContractVersion` is the base option contract that the repository requires.

- The engine declares the value it supports. The current value is `1`.
- A repository that requires a newer contract fails evaluation. The server must
  update its base before it can use the repository.
- A repository must not raise it for a change that only touches its own modules.

## `backendVersion`

`backendVersion` is a module's option-shape version.

- It is recorded in every installed page header:
  `# @server-module repo=<repo> input=<input> id=<id> rev=<rev> backendVersion=<n>`.
- `server-modules check` compares the header with the locked module.
- A page with the same version is never rewritten by `install` or `ensure`.
- A page behind the locked version is stale. The build prints a warning and
  `check` fails. `reinstall` writes the new header.
- A stale page continues to evaluate until an option change makes evaluation
  fail. The page is not migrated automatically.

Bump `backendVersion` when any of these change:

- an option name;
- an option type;
- an option default that the page displays;
- the service registry fields a page depends on;
- the option path root or the required instance shape.

Do not bump `backendVersion` for a description-only catalogue change. Bump
`version` instead.

## Reinstall decision table

| Change | `version` | `backendVersion` | Action on an installed page |
| --- | --- | --- | --- |
| README or description text | keep or bump | keep | None. |
| Catalogue metadata that the page does not read | bump | keep | None. |
| New option with a default | bump | bump | `server-modules reinstall <repo>:<id>` then rebuild. |
| Renamed or removed option | bump | bump | Disable the page, rebuild, reinstall, enable, rebuild. |
| Changed option type | bump | bump | Disable the page, rebuild, reinstall, enable, rebuild. |
| Changed page template tokens or structure | bump | bump | `server-modules reinstall <repo>:<id>`. |
| New dependency page | bump | keep | `server-modules install <repo>:<id>` installs the missing dependency page. |
| Duplicate policy change | keep | keep | No rewrite. `check` reports policy drift; reinstall only when the user chooses. |
| Repository URL or revision change | keep | keep | Rebuild, then `check`. |

Disable the page before a reinstall that changes an option type. A rebuild with
the old page and the new factory can fail evaluation.

## Version matrix

| Case | Result |
| --- | --- |
| Same API and base contract | Build and check pass. |
| Unsupported API version | Evaluation fails with a clear error. |
| Higher base contract version | Evaluation fails with a clear error. |
| Stale page backend version | Build warns, `check` fails, reinstall fixes. |
| Current page backend version | No rewrite. |

## Ownership

- `apiVersion` and `baseContractVersion` are owned by the engine and the design
  set.
- `backendVersion` is owned by the module author.
- A version rule change updates the owning design document, this file, the
  implementation plan and the matching gate in one change set.
