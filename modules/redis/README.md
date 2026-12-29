# Redis

`redis` is a service module for `ojuny-modular-server`. It runs a shared
Redis-compatible cache and queue host with an optional Valkey package override.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `immich`
- `nextcloud`
- `outline`
- `authelia`
- `kener`
- `healthchecks`
- `paperless`
- `yopass`
- `matrix-synapse`
- `plausible`
- `ghostfolio`
- `netbird`

## Install and enable

```console
server-modules install ojuny-server-modules:redis
```

Enable the module on the installed page and rebuild. Select `valkey` in the
implementation option to run the Valkey package instead of Redis.

## Ports and DNS

- TCP port: `6379`.
- Binds to `127.0.0.1` by default.
- Registered as a local TCP service, not as a proxied web service.

## Data

Redis state is stored in the systemd state directory for the `redis` server
instance under `/var/lib`.

## Secrets

Redis listens on loopback without a password by default. No secret is stored in
the flake.

## Remove

```console
server-modules remove ojuny-server-modules:redis
```

Disable the page first and rebuild. Remove modules that depend on it first.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not expose remote unauthenticated access.
