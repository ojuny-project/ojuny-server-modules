# Immich

`immich` is a service module for `ojuny-modular-server`. It runs the Immich
photo and video library stack with server, machine learning and local Redis
services.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`
- any of `garage`, `rustfs` or `seaweedfs`

The PostgreSQL dependency page is installed before Immich. The factory registers
the `immich` database in the shared PostgreSQL instance and configures the
`pgvector` and `vectorchord` extensions required by Immich. Redis is provided
by the Immich service unit on a local Unix socket.

## Install and enable

```console
server-modules install ojuny-server-modules:immich
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `2283`.
- Machine-learning port: `3003` on loopback.
- Internal name: `immich.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/api/server/ping`.

Set `publicHost` when the library must be reachable through the public TLS
proxy.

## Data

- `/var/lib/ojuny/immich`: uploaded photos, videos and generated derivatives.
- `/var/cache/immich`: machine-learning model cache.
- PostgreSQL database: `immich`.

Set `mediaDir` to a mounted data disk or share before uploading large
libraries. Configure optional S3 object storage in the Immich admin UI when
using `garage`, `rustfs` or `seaweedfs`.

## Secrets

No secret is stored in the flake. The database uses local peer authentication
for the `immich` system user and database role. Immich settings and API keys
are managed in the web UI.

## Remove

```console
server-modules remove ojuny-server-modules:immich
```

Disable the page first and rebuild. Stop the services before removing the
PostgreSQL database, Redis data and media directory separately.

## Limits

- No backup field.
- No Docker page dependency.
- Optional object storage and monitoring integration is not configured
  automatically.
