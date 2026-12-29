# Kener

`kener` is a service module for `ojuny-modular-server`. It runs Kener as a
status page and uptime monitor backed by the shared Redis service.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `redis`

The dependency page is installed automatically. Kener connects to the shared
Redis server at `127.0.0.1:6379` by default.

## Install and enable

```console
server-modules install ojuny-server-modules:kener
```

Enable Redis and Kener on their pages and rebuild.

## Ports and DNS

- Port: `3003`.
- Internal name: `kener.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Kener SQLite database and state: `/var/lib/kener`.
- Generated secret environment file: `/var/lib/ojuny/kener/kener.env`.

## Secrets

`ojuny-kener-secrets.service` generates `KENER_SECRET_KEY` in the environment
file when it is missing. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:kener
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Status monitors and pages are configured through the Kener web interface.
