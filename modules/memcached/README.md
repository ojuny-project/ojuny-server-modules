# Memcached

`memcached` is a service module for `ojuny-modular-server`. It runs a shared
Memcached in-memory cache on loopback for applications that use memcached.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Application modules such as file sync and web applications depend on this
shared cache.

## Install and enable

```console
server-modules install ojuny-server-modules:memcached
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- TCP port: `11211` on `127.0.0.1` by default.
- Exposure: `local`. The cache is never published by the reverse proxy.
- A Unix socket at `/run/memcached/memcached.sock` can be enabled instead.

## Data

Memcached keeps all values in memory. Nothing is persisted across restarts.

## Secrets

No authentication or secret is configured. Bind to loopback or a private
network only.

## Remove

```console
server-modules remove ojuny-server-modules:memcached
```

Disable the page first and rebuild. Cached entries are discarded.

## Limits

- No backup field.
- No Docker page dependency.
- Values are lost on service restart.
- The module does not configure TLS or SASL authentication.
