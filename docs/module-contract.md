# Module contract

This document is the author-facing contract for a server-modules repository. The
normative design set lives in `ojuny-modular-server/docs/design/`. When this
document and the design set disagree, report the conflict before changing code.

## Repository output

A module repository is a flake. It exposes its registration at exactly this
path:

```nix
serverModules.repository.<name> = {
  name = "<name>";
  url = "<declared url>";
  apiVersion = 1;
  baseContractVersion = 1;
  modules = {
    <id> = {
      id = "<id>";
      name = "Display name";
      description = "A description longer than one word.";
      version = 1;
      backendVersion = 1;
      kind = "service";
      factory = "mkExample";
      optionPath = "example";
      page = ./modules/<id>/page.nix;
      dependencies = [ ];
      requiresRepositories = [ "<repo>" ];
      reusable = false;
      defaultInstance = null;
      services = [
        {
          name = "Example";
          hostName = "example";
          protocol = "http";
          port = 4321;
          expose = "proxy";
          authentication = "separate";
        }
      ];
    };
  };
};
```

A meta-module uses `kind = "meta"` and `members` instead of `factory`,
`optionPath`, `page`, `reusable` and `defaultInstance`.

The canonical repository also exposes:

```nix
lib.mkRepository = {
  name,
  url,
  apiVersion ? 1,
  baseContractVersion ? 1,
  modules,
}: { /* validated registration */ };

lib.<factory> = import ./factories/<id>.nix;
```

The repository flake reads each module's metadata and exposes its factory under
the metadata `factory` name. The source file stays `factories/<id>.nix`, so a
hyphenated ID never becomes a Nix attribute name.

`serverModulesEngine` discovers an input when it exposes
`serverModules.repository`. An input without that path is ignored.

The engine derives each repository's manifest `lockedUrl` from the locked node
of its direct flake input, resolved through the lock file's root inputs map. It
uses the node's `url` when present, `path` for path inputs, and formats
`github`, `gitlab` and `sourcehut` nodes canonically as
`<type>:<owner>/<repo>` (with `?host=<host>` when the node has a `host`), so a
locked GitHub repository URL matches its declared URL instead of becoming a
store path.

## Frozen values

| Value | Grammar or value |
| --- | --- |
| Option path | `ojuny.servermodules` |
| Repository name | `[a-z][a-z0-9_-]*` |
| Module ID | `[a-z][a-z0-9-]*` |
| Option path | `[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)*` |
| Instance name | `[a-z][a-z0-9_]*` |
| Factory signature | `{ instance ? null, name ? null, optionPath ? null }` |
| Page target | `modules/00-modules/<name>.nix` |
| Installed module name | `server-<name>` |
| Page provenance marker | `@server-module` |
| Manifest path | `/etc/ojuny/server-modules/inputs.json` |
| Duplicate policies | `priority`, `prefix` |
| Default duplicate policy | `priority` |

A module ID may contain a hyphen. An option path segment may not.

## `mkRepository`

`mkRepository` rejects:

- a repository name that does not match `[a-z][a-z0-9_-]*`;
- an empty URL;
- an `apiVersion` other than `1`;
- a `baseContractVersion` other than `1`;
- a module key that does not match `[a-z][a-z0-9-]*`, or a module `id` that
  differs from its key;
- a service or reusable module without a factory, an option path or a page;
- a page that is not a path, does not exist, is not
  `modules/<id>/page.nix`, or is not next to a `metadata.json` that names the
  same module ID;
- a meta-module without members;
- a dependency, integration or member that is not a bare local ID or `<repo>:<id>`;
- a dependency or integration entry that is not a reference or `{ anyOf = [ ... ]; }`, or an empty or duplicate `anyOf` group;
- a local dependency, integration or member that does not resolve in the repository;
- a required repository name that does not match `[a-z][a-z0-9_-]*`;
- an unsupported `reusable` or `defaultInstance` value;
- a service entry with a missing or unknown field, an invalid protocol, a
  negative or non-integer port, an invalid expose or authentication value, or
  an invalid `hostName`;
- an unknown metadata field;
- a duplicate declared repository name across a repository set.

The error lists every failing rule. A registration that fails `mkRepository`
fails evaluation.

## Metadata

Every module has `modules/<id>/metadata.json` and `modules/<id>/README.md`.

| Field | Type | Required | Meaning |
| --- | --- | --- | --- |
| `schemaVersion` | integer | yes | Metadata schema version. Currently `1`. |
| `id` | string | yes | Module ID, equal to the directory name. |
| `name` | string | yes | Display name. |
| `description` | string | yes | More than one word. |
| `version` | integer | yes | Catalogue version. |
| `backendVersion` | integer | yes | Option-shape version. |
| `kind` | string | yes | `service`, `reusable` or `meta`. |
| `factory` | string | service, reusable | Attribute exported under `lib`. |
| `optionPath` | string | service, reusable | Dotted option root under `ojuny`. |
| `page` | string | service, reusable | `modules/<id>/page.nix`. |
| `dependencies` | array of references or `{ anyOf = [...] }` | yes | Hard dependencies or OR-dependency groups. |
| `integration` | array of references or `{ anyOf = [...] }` | no | Optional integration providers; defaults to `[]`. |
| `requiresRepositories` | array of strings | yes | Repository names that must be present and locked. |
| `reusable` | boolean | service, reusable | `false` for a service, `true` for a reusable module. |
| `defaultInstance` | string or null | reusable | Suggested first instance. `null` for a service. |
| `services` | array of objects | service, reusable | Optional service access metadata. Omitted for meta-modules. |
| `members` | array of strings | meta | Local IDs or `<repo>:<id>`. |

`reusable` must be `false` for `kind = "service"` and `kind = "meta"`. It must
be `true` for `kind = "reusable"`. Unknown fields are rejected. A meta-module
has no `factory`, `optionPath`, `page`, `reusable`, `defaultInstance` or
`services`.

A description of one word is rejected. Every module needs a README.

### Service access metadata

Each entry in `services` describes one service endpoint that the module
registers. All fields are required and unknown fields are rejected:

| Field | Type | Meaning |
| --- | --- | --- |
| `name` | string | Display name for the service. |
| `hostName` | string or null | Default DNS label, or `null` when the service has no public or proxied host name. Reusable modules may use the `{instance}` token. |
| `protocol` | string | `http`, `https`, `tcp` or `udp`. |
| `port` | integer | Service port. Use `0` when the service has no network port. Must be at least `0`. |
| `expose` | string | `proxy`, `direct`, `vpn-only` or `local`. |
| `authentication` | string | `separate`, `integrated`, `shared` or `none`. |

`authentication = "integrated"` means the service uses system PAM
authentication or the integrated Nix-backed LDAP directory. `separate` means
the service has its own login or auth flow. `shared` means it relies on another
service's login or session. `none` means it has no authentication. Local-only
services without a web UI use `protocol = "tcp"`, `expose = "local"`,
`hostName = null` and port `0` or their known port.

The `{instance}` token is valid only for a reusable module. A reusable service
entry can use it in `hostName`, for example `"{instance}"` for nginx.

The engine copies each module's `services` list into the manifest module record
as an array; meta-modules get an empty array. The manifest also records the
configured `<hostname>.<domain>` as top-level `serverHost`.

## Page template

`modules/<id>/page.nix` is a text template with substitution tokens. The CLI
renders it into `modules/00-modules/<name>.nix` and rejects a missing token.

| Token | Value |
| --- | --- |
| `@input@` | Flake input name. |
| `@repo@` | Declared repository name. |
| `@id@` | Module ID. |
| `@rev@` | Locked input revision. |
| `@backendVersion@` | Module backend version. |
| `@factory@` | Factory attribute name. |
| `@moduleName@` | Installed flake module name, `server-<name>`. |
| `@name@` | Resolved service ID. |
| `@optionRoot@` | Root option path under `ojuny`, without the instance. |
| `@instanceName@` | Instance name for a quoted string, or an empty string. |
| `@optionPath@` | Full option path under `ojuny`, including the instance. |
| `@instance@` | `null` or a quoted instance name. |

Required structure:

```nix
# @server-module repo=@repo@ input=@input@ id=@id@ rev=@rev@ backendVersion=@backendVersion@

{ inputs, ... }:
{
  flake.modules.nixos.@moduleName@ = {
    imports = [
      (inputs.@input@.lib.@factory@ {
        name = "@name@";
        optionPath = "@optionRoot@";
        instance = @instance@;
      })
    ];

    config = {
      # @option widget = "switch"; label = "Enable @name@"; group = "Service";
      ojuny.@optionPath@.enable = false;
    };
  };
}
```

Rules:

- The first line is the provenance header. The exact field order is `repo`,
  `input`, `id`, `rev`, `backendVersion`.
- Every required token appears at least once.
- No other `@token@` appears.
- No `@template` or `@snippet` marker appears. They are not scanner controls.
- Every `ojuny.<path> = ...` assignment carries its `@option` annotation on the
  line above it.
- An annotated assignment is a direct binding in a plain attribute set. It is
  never inside a list literal, a function body, `lib.mkMerge`, `map`,
  `forEach`, `lib.optionalAttrs` or another apply node.
- The page declares no options. The factory declares the options.

A service family page may expose one switch per member instead of one global
enable. Every service still defaults to off.

## Factory

A factory file returns two nested functions:

```nix
{ instance ? null, name ? null, optionPath ? null }:
{ config, lib, ... }:
{
  options.ojuny.example = { ... };
  config = { ... };
}
```

Rules:

- `instance` is `null` for a service and a non-null instance name for a
  reusable module. A factory rejects a missing instance when reusable and a
  non-null instance when not reusable.
- `name` defaults to `<id>` for a service and `<id>_<instance>` for a reusable
  instance. Under prefix mode the CLI passes `<repo>_<id>` or
  `<repo>_<id>_<instance>`.
- `optionPath` defaults to the metadata option path. Under prefix mode the CLI
  passes the prefixed root, for example `acme_media.movies`. A repository name
  may contain hyphens; the option-path prefix replaces them with underscores.
  The factory declares its option root from this value and its nested
  attributes explicitly. It never splits a dotted string into an attribute
  path.
- The option namespace is `ojuny.<optionPath>` for a service and
  `ojuny.<optionPath>.<instance>` for a reusable instance. The instance segment
  is the only dynamic option path segment that a reusable factory needs.
- Every factory registers `ojuny.services.<name>`.
- Every user-facing default under `config.ojuny.<optionPath>` uses
  `lib.mkDefault`.
- No option path is quoted, and no option path is built from a dotted string.
- The factory declares no `ojuny.backup` and no backup path.
- The factory does not depend on a Docker settings page or a container editor.
  A module that needs containers declares its own `virtualisation.oci-containers`
  configuration.
- The factory does not assume a backend is copied into the base server.

### Nested option paths

A service family shares an option root:

- `media-stack` uses `optionPath = "media"` and declares
  `options.ojuny.media`.
- `media-movies` uses `optionPath = "media.movies"` and declares
  `options.ojuny.media.movies`.
- `media-movies` depends on `media-stack`, so the root exists.

The factory writes the nested attribute assignment explicitly:

```nix
options.ojuny.${resolvedOptionPath}.movies = { ... };
```

It does not call `lib.setAttrByPath "ojuny.media.movies"` and does not quote
the option path.

## Service registry

Every factory registers its service in the base registry:

```nix
ojuny.services.<name> = {
  enable = true;
  displayName = "Example";
  description = "Example service";
  port = 4321;
  protocol = "http";
  hostName = "example";
  expose = "proxy";
  dashboard.category = "Services";
};
```

| Field | Meaning |
| --- | --- |
| `enable` | The service is active. |
| `displayName` | Dashboard label. |
| `description` | Dashboard description. |
| `port` | Service port. Zero means no direct HTTP link. |
| `protocol` | `http`, `https`, `tcp` or `udp`. |
| `hostName` | DNS label. |
| `publicHost` | Optional public FQDN. |
| `expose` | `proxy`, `direct`, `vpn-only` or `local`. |
| `proxy.*` | Caddy virtual host settings. |
| `dns.*` | Local DNS record settings. |
| `dashboard.*` | Dashboard visibility, category and icon. |
| `health.*` | Dashboard health check. |

The registry has no `backup` field. A module must not add one.

## Dependencies and required repositories

- `dependencies` is a list of hard dependency entries. Each entry is either a
  module reference string (local ID or `<repo>:<id>`) or an OR group
  `{ "anyOf": [ "<ref>", ... ] }`.
- An OR group is satisfied by any one provider in the group. A plain string is
  a one-provider group and is always required.
- A dependency group must have at least one provider in the resolved catalogue.
  A plain dependency that is not in the catalogue is an error. An OR group with
  no available provider is an error.
- A missing dependency page is installed before the requested page. For an OR
  group, install prefers an already installed provider whose page exists; when
  none is installed it installs the first available provider in metadata order.
- A dependency cycle is an error.
- `integration` uses the same reference or `{ "anyOf": [...] }` entry format and
  describes optional providers. It defaults to `[]`, does not affect install,
  and does not block removal.
- Build-time evaluation asserts that every installed page has an installed page
  satisfying each hard dependency group. For an OR group, any installed provider
  satisfies it.
- `requiresRepositories` names repositories that must be present and locked.
  A module that imports another repository's factory lists that repository.
- A dependency does not install a repository. `requiresRepositories` does.
- A meta-module's `members` use the same reference syntax. `ensure` installs
  missing member pages and their missing dependencies.

## Meta-modules

A meta-module is a catalogue bundle with no page of its own.

- `kind = "meta"` and a non-empty `members` list.
- No `factory`, `optionPath`, `page`, `reusable` or `defaultInstance`.
- `install` and `ensure` install its members.
- `reinstall` and `remove` are refused. Operate on the member pages
  individually.
- A member page with a matching `backendVersion` is not rewritten.

## Reusable modules

A reusable module declares `kind = "reusable"`, `reusable = true` and a
`defaultInstance`.

- The instance name matches `[a-z][a-z0-9_]*`.
- Each instance gets its own page under `modules/00-modules/<name>.nix`, its own
  flake module `server-<name>`, its own option namespace
  `ojuny.<optionPath>.<instance>` and its own `ojuny.services.<name>` entry.
- The default name is `<id>_<instance>`. Under prefix mode it is
  `<repo>_<id>_<instance>`.
- The option root is the metadata option path, prefixed under prefix mode. The
  instance is appended after the root.

## Provenance and path safety

Every installed page starts with:

```nix
# @server-module repo=<repo> input=<input> id=<id> rev=<rev> backendVersion=<n>
```

`server-modules check` reads it. A page whose input or repository is missing is
orphaned and fails evaluation. A page behind the locked `backendVersion` is
stale and requires `reinstall`.

The install directory `modules/00-modules/` may also contain Nix files that are
not installed module pages, such as the `00-page.nix` settings page. Files
without the `@server-module` provenance marker are ignored by the engine and
the CLI. A file that contains the marker but fails the provenance header format
is reported by the CLI as `malformed-header`.

The CLI rejects absolute page paths, `..` segments, symlinks, writes outside
`modules/00-modules/`, a file name that differs from the resolved service ID, and a
header that names a different input or repository. It never writes to a store
path, a flake input or a backend path. It stages additions and removals with
`git add`.

## Versioning

`apiVersion`, `baseContractVersion` and `backendVersion` have separate jobs.
See `docs/versioning.md`.

## Limits

- No backend copy into the base.
- No arbitrary URL in a page.
- No module code execution during install or preview.
- No automatic page migration after a policy change.
- No backup integration.
- No Docker settings page or container editor dependency.
- No dynamic option path from a dotted string.
- No quoted option attribute path.
