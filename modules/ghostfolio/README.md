# Ghostfolio

`ghostfolio` is a service module for `ojuny-modular-server`. It runs the
Ghostfolio investment and portfolio tracker with PostgreSQL and Redis.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

Dependency pages are installed automatically. Ghostfolio can use a local
database and Redis instance or a shared instance when local creation is
disabled.

## Install and enable

```console
server-modules install ojuny-server-modules:ghostfolio
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3333`.
- Internal name: `ghostfolio.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- PostgreSQL database: `ghostfolio`, owned by role `ghostfolio`.
- Redis server: `ghostfolio` instance on `127.0.0.1:6379` by default.
- Generated secrets file: `/var/lib/ojuny/ghostfolio/ghostfolio.env`.

## Secrets

`ojuny-ghostfolio-secrets.service` generates `JWT_SECRET_KEY` and
`ACCESS_TOKEN_SALT` on first start. PostgreSQL uses local socket peer
authentication. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:ghostfolio
```

Disable the page first and rebuild. Remove the database, Redis data and secrets
file separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Market data providers are configured in Ghostfolio's own settings.
