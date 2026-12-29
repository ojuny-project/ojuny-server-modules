# FreshRSS

`freshrss` is a service module for `ojuny-modular-server`. It runs the FreshRSS
PHP RSS aggregator on PostgreSQL behind the core proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. FreshRSS provisions its
database and role on the local PostgreSQL server.

## Integration

- `miniflux`, `commafeed`: optional RSS reader alternatives.

## Install and enable

```console
server-modules install ojuny-server-modules:freshrss
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `8094`.
- Internal name: `freshrss.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- FreshRSS data: `/var/lib/ojuny/freshrss/data`.
- Generated administrator password: `/var/lib/ojuny/freshrss/admin-password`.
- PostgreSQL database: `freshrss`, owned by role `freshrss`.

## Secrets

`ojuny-freshrss-secrets.service` generates the administrator password on first
start and stores it with mode `0400`. PostgreSQL uses local socket peer
authentication. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:freshrss
```

Disable the page first and rebuild. Remove the data directory and database
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The generated password is not rotated automatically.
