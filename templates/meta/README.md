# <name>

`<id>` is a meta-module for `ojuny-modular-server`. It has no page, factory or
option path. Install and ensure install its members.

## Required repositories

- `<repo>`

## Members

- `<member>`

Add one entry per member to `metadata.json`. A local member is a bare module
ID. A cross-repository member is `<repo>:<id>`.

## Install and enable

```console
server-modules ensure <repo>:<id>
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Data and secrets

Every member page owns its data paths and secrets.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove <repo>:<member>
```

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
