# Teedy

`teedy` is a service module for `ojuny-modular-server`. It runs the Teedy
document management system in an OCI container and connects it to the shared
PostgreSQL database.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. The PostgreSQL server must be
reachable from the container through `databaseHost`.

## Integration

- `docspell` and `paperless` are alternative document management systems.

## Install and enable

```console
server-modules install ojuny-server-modules:teedy
```

Enable the module on the installed page and rebuild. The module creates the
Teedy database and role on first start. Set an administrator email and bcrypt
password hash to initialize the first administrator account.

## Ports and DNS

- Web port: `8087` on loopback when proxied.
- Internal name: `teedy.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- PostgreSQL port: `5432`.

## Data

- Document and data directory: `/var/lib/ojuny/teedy`, mounted at `/data` in
  the container.
- Database password file: `/var/lib/ojuny/teedy/database.env`.

## Secrets

`ojuny-teedy-secrets.service` generates the PostgreSQL password in the
database environment file when it is missing. The admin password is stored as a
bcrypt hash in `adminPasswordHash` or left empty to skip initial admin
creation. No plain secret is stored in the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:teedy
```

Disable the page first and rebuild. Remove the data directory and the Teedy
database separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- PostgreSQL must accept container connections through the configured host.
