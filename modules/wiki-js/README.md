# Wiki.js

`wiki-js` is a service module for `ojuny-modular-server`. It runs the Wiki.js
wiki server backed by PostgreSQL.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Wiki.js uses a local PostgreSQL
database and role with peer authentication over `/run/postgresql`.

## Integration

The module can be paired with `outline` or `bookstack` as alternative wiki
services. No automatic wiring is required.

## Install and enable

```console
server-modules install ojuny-server-modules:wiki-js
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3006`.
- Internal name: `wiki.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- PostgreSQL database and role: `wiki` by default, controlled by `database`.
- Wiki.js uploads and local state: `/var/lib/wiki-js`.

## Secrets

Wiki.js uses PostgreSQL peer authentication; no database password is stored in
the flake. Set an optional `environmentFile` to provide secrets such as mail or
storage credentials.

## Remove

```console
server-modules remove ojuny-server-modules:wiki-js
```

Disable the page first and rebuild. Remove the database and `/var/lib/wiki-js`
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The initial administrator account is created through the Wiki.js setup page.
