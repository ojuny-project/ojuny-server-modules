# Docspell

`docspell` is a service module for `ojuny-modular-server`. It runs the
Docspell rest server and job executor in OCI containers against the shared
PostgreSQL database, with PostgreSQL full-text search enabled.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The PostgreSQL dependency page is installed automatically. Docspell requires
the shared PostgreSQL service to be enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:docspell
```

Enable PostgreSQL, then enable the module on the installed page and rebuild.
Docspell creates its database role and database on first start.

## Ports and DNS

- Rest server HTTP port: `7880`.
- Internal name: `docspell.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, or `direct`.

## Data

- PostgreSQL database: `docspell`.
- Generated secret environment file: `/var/lib/ojuny/docspell/docspell.env`.
- Documents and extracted data are stored in the PostgreSQL database and file
  store configured by Docspell's defaults.

## Secrets

`ojuny-docspell-secrets.service` generates the database password, server auth
secret and admin endpoint secret in the environment file. The PostgreSQL role
password is synchronized from that file by `ojuny-docspell-db.service`. No
secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:docspell
```

Disable the page first and rebuild. The PostgreSQL database remains on disk.

## Limits

- No backup field.
- No Docker page dependency.
- The containers use host networking to reach loopback PostgreSQL, so only the
  Docspell loopback port is published through the proxy.
- Docspell addons are disabled.
