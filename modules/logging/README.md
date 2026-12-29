# Logging stack bundle

`logging` is a meta-module for `ojuny-modular-server`. It has no page, factory,
or option path. Install and ensure install its member pages and their missing
dependencies.

## Required repositories

- `ojuny-server-modules`

## Dependencies and members

The bundle members are local module IDs:

- `loki`
- `alloy`

Optional integrations include `monitoring` and an S3-compatible object store
from the `garage`, `rustfs`, and `seaweedfs` modules.

## Install and enable

```console
server-modules ensure ojuny-server-modules:logging
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable each member on its own page and rebuild.

## Ports and DNS

Every member page registers its own service. See the `loki` and `alloy` README
files.

## Data and secrets

Every member page owns its data paths and secrets.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:loki
server-modules remove ojuny-server-modules:alloy
```

Disable each page first and rebuild.

## Limits

- No page, factory or option path.
- No Docker page dependency.
- `reinstall` and `remove` are refused for the bundle. Operate on the members.
