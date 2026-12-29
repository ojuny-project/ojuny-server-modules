# Firefly III

`firefly-iii` is a service module for `ojuny-modular-server`. It runs the
Firefly III personal finance manager on PostgreSQL or MariaDB behind the core
proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `any-of(mariadb, postgresql)`

The `database` option selects PostgreSQL or MariaDB. The module provisions its
own database and role on the local database server.

## Integration

- `firefly-iii-data-importer`: optional transaction import companion.
- `actual`: optional alternative budget tracker.

## Install and enable

```console
server-modules install ojuny-server-modules:firefly-iii
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `8091`.
- Internal name: `firefly.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Application data: `/var/lib/ojuny/firefly-iii/data`.
- Application key: `/var/lib/ojuny/firefly-iii/app-key` (generated when missing).
- Database: `firefly`, owned by role `firefly`.

## Secrets

`ojuny-firefly-iii-secrets.service` generates the Laravel application key. The
database uses local socket peer authentication, so no password is stored in the
flake. Put SMTP or other integration secrets in an environment file outside the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:firefly-iii
```

Disable the page first and rebuild. Remove the data directory and database
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Local database provisioning requires a local PostgreSQL or MariaDB server.
