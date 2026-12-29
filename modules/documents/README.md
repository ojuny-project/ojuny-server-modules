# Documents

`documents` is a meta-module for `ojuny-modular-server`. It bundles the
Paperless document stack with its conversion and text extraction helpers. It
has no page, factory or option path.

## Required repositories

- `ojuny-server-modules`

## Members

- `paperless`
- `gotenberg`
- `tika`

## Integrations

The bundled stack works with PostgreSQL, Redis and one of Garage, RustFS or
SeaweedFS for S3-compatible storage. Those services are optional integrations
from the bundle's point of view; enable the chosen database, cache and object
store before enabling the member pages.

## Install and enable

```console
server-modules ensure ojuny-server-modules:documents
```

`install` on a meta-module runs the same ensure operation. It installs every
missing member page and every missing dependency, then leaves current member
pages untouched. Enable Paperless, Gotenberg and Tika on their own pages and
rebuild.

## Data and secrets

Every member page owns its data paths and secrets. PostgreSQL, Redis and the
S3 provider keep their own state.

## Remove

A meta-module has no page. Remove the member pages individually:

```console
server-modules remove ojuny-server-modules:paperless
server-modules remove ojuny-server-modules:gotenberg
server-modules remove ojuny-server-modules:tika
```

## Limits

- No page, factory or option path.
- No backup field.
- No Docker page dependency.
