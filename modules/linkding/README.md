# Linkding

`linkding` is a service module for `ojuny-modular-server`. It runs Linkding as a
lightweight bookmark manager with SQLite by default and optional shared
PostgreSQL support.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integration includes `postgresql` when `databaseType` is
`postgres`.

## Install and enable

```console
server-modules install ojuny-server-modules:linkding
```

Enable the module on the installed page and rebuild. Create the first account
through the web interface.

## Ports and DNS

- Port: `9090`.
- Internal name: `linkding.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Data directory: `/var/lib/ojuny/linkding`.
- Subdirectories: `favicons`, `previews`, and `assets`.
- PostgreSQL database `linkding` when `databaseType` is `postgres`.

## Secrets

No secret is stored in the page or metadata. The Django secret and user
passwords live inside the data directory.

## Remove

```console
server-modules remove ojuny-server-modules:linkding
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- PostgreSQL mode expects the shared PostgreSQL service over
  `/run/postgresql`.
