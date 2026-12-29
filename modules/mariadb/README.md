# MariaDB

`mariadb` is a service module for `ojuny-modular-server`. It runs a shared
MariaDB database host for server modules that depend on it.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `firefly-iii`, `bookstack`, `photoprism`,
`seafile`, and `grocy`. Dependent modules add their databases to
`ojuny.mariadb.databases`.

## Install and enable

```console
server-modules install ojuny-server-modules:mariadb
```

Enable the module on the installed page and rebuild. Add database names to the
`databases` list on the page; each database creates a same-name user with full
privileges on it.

## Ports and DNS

- Port: `3306` (Unix socket at `/run/mysqld/mysqld.sock`).
- Local-only service with no dashboard entry.

## Data

- MariaDB data directory: `/var/lib/mysql`.

## Secrets

MariaDB users created from `databases` use Unix socket authentication. No
password is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:mariadb
```

Disable the page first and rebuild. Remove dependent module pages first.

## Limits

- No backup field.
- No Docker page dependency.
- Databases are created on demand and never dropped automatically.
