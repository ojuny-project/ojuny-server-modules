# Send

`send` is a service module for `ojuny-modular-server`. It runs Send for
expiring, client-side encrypted file sharing and uses the shared Redis cache.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `redis`

The dependency page is installed automatically. Send connects to the shared
Redis service instead of starting a private one.

## Integration

- `pairdrop` and `gokapi` are alternative file transfer services.

## Install and enable

```console
server-modules install ojuny-server-modules:send
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback HTTP port: `1443`.
- Internal name: `send.<server-hostname>.<domain>`.
- Exposure: `proxy` through the reverse proxy.

## Data

- Upload directory: `/var/lib/send/uploads`, managed by the Send service.
- Share metadata lives in the shared Redis instance.

## Secrets

No secret is stored in the page or the metadata. Encrypted file shares are
decrypted in the browser. When the shared Redis requires a password, supply a
Redis password file outside the flake with `redisPasswordFile`.

## Remove

```console
server-modules remove ojuny-server-modules:send
```

Disable the page first and rebuild. Existing shares in `/var/lib/send` are not
removed automatically.

## Limits

- No backup field.
- No Docker page dependency.
- Multi-instance Redis is provided by the separate `redis` module.
