# Databases

`databases` is a service module for `ojuny-modular-server`. It runs the shared
PostgreSQL and MariaDB instances that other modules use, and creates the
databases and owners that the page lists.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:databases
```

Enable the module on the installed page and rebuild.

## Ports and DNS

PostgreSQL listens on port 5432 and MariaDB on port 3306. Both are registered
with `expose = "local"` and `port = 0`, so the dashboard, DNS and proxy do not
publish them.

## Data

- PostgreSQL data: owned by the `postgresql` service under its default state
  directory.
- MariaDB data: owned by the `mysql` service under its default state
  directory.

## Secrets

The database roles use local socket authentication. There is no password file
in the flake. Supply a secret file or an environment file outside the flake
when a remote client needs a password.

## Remove

```console
server-modules remove ojuny-server-modules:databases
```

Disable the page first and rebuild. Modules that depend on this page must be
removed first.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not manage remote database servers.
