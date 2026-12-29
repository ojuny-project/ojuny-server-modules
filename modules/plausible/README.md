# Plausible

`plausible` is a service module for `ojuny-modular-server`. It runs Plausible
Community Edition with PostgreSQL for application data and ClickHouse for
analytics events.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `clickhouse`

Dependency pages are installed automatically. The module registers its database
with the shared PostgreSQL host and uses the shared ClickHouse service.

## Install and enable

```console
server-modules install ojuny-server-modules:plausible
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `8000`.
- Internal name: `plausible.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- PostgreSQL database: `plausible`, with the `citext` extension.
- ClickHouse database: `default`.
- Application runtime state: `/var/lib/plausible`.

## Secrets

`ojuny-plausible-secrets.service` generates the Phoenix secret key base in
`/var/lib/ojuny/plausible/secret-key-base`. Set `admin_email` together with an
`admin_password_hash_file` containing a bcrypt hash to seed the administrator.

## Remove

```console
server-modules remove ojuny-server-modules:plausible
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- SMTP credentials are not stored in the flake.
