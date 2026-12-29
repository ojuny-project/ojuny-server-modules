# Matrix Synapse

`matrix-synapse` is a service module for `ojuny-modular-server`. It runs the
reference Matrix homeserver with PostgreSQL storage and optional Redis support
for workers and federation.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

Missing dependency pages are installed automatically. PostgreSQL is required.
Enable Redis before setting `redis_enable` to `true`.

## Install and enable

```console
server-modules install ojuny-server-modules:matrix-synapse
```

Enable the PostgreSQL page, then enable this module on its page and rebuild.

## Ports and DNS

- HTTP client and federation port: `8008` by default.
- Internal name: `matrix.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.
- Set `server_name` to the public Matrix domain before the first start.

## Data

- State directory: `/var/lib/matrix-synapse`.
- Media store: `/var/lib/matrix-synapse/media_store`.
- PostgreSQL database: `matrix_synapse` owned by role `matrix_synapse`.
- Signing key: `/var/lib/matrix-synapse/homeserver.signing.key`, generated on
  first start.

## Secrets

Synapse generates its signing key on first start. The PostgreSQL connection
uses the local socket and the `matrix_synapse` role. Boundary, SMTP and other
secrets belong in a file referenced by
`services.matrix-synapse.extraConfigFiles`, not in the page.

## Remove

```console
server-modules remove ojuny-server-modules:matrix-synapse
```

Disable the page first and rebuild. The database and state directory remain
until removed separately.

## Limits

- No backup field.
- No Docker page dependency.
- Federation delegation and TLS certificates are managed outside this module.
- Workers are not declared; configure them through `services.matrix-synapse`.
