# Umami

`umami` is a service module for `ojuny-modular-server`. It runs the Umami web
analytics application with a PostgreSQL database.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Umami uses the local PostgreSQL
service through a Unix socket.

## Integration

The module can be paired with `plausible` or `goatcounter` as alternative web
analytics services. No automatic wiring is required.

## Install and enable

```console
server-modules install ojuny-server-modules:umami
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3005`.
- Internal name: `umami.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- PostgreSQL database: `umami`, owned by the `umami` role.
- Application secret: `/var/lib/ojuny/umami/app-secret`.

## Secrets

`ojuny-umami-secrets.service` generates a random application secret in
`/var/lib/ojuny/umami/app-secret` when the file is empty. Set `database_url`
to use an external PostgreSQL connection string instead of the local database.

## Remove

```console
server-modules remove ojuny-server-modules:umami
```

Disable the page first and rebuild. Remove the database and the secret file
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- A PostgreSQL server is required for Umami 3.x.
