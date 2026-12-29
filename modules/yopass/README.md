# Yopass

`yopass` is a service module for `ojuny-modular-server`. It runs the Yopass
client-side encrypted one-time secret sharing service backed by Redis.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `redis`

The dependency page is installed automatically. When the shared `redis` page is
enabled, Yopass uses its port; otherwise the module runs a private Redis server
instance for Yopass.

## Integration

The module can be paired with `privatebin` or `microbin` as alternative secret
sharing services. No automatic wiring is required.

## Install and enable

```console
server-modules install ojuny-server-modules:yopass
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `1337`.
- Internal name: `yopass.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- One-time secrets are stored in Redis under the default Redis data directory.
- Uploaded files are stored in `/var/lib/yopass/files`.

## Secrets

No secret is stored in the page, metadata or Nix store. Optional server
settings such as API tokens or webhook secrets can be supplied through an
environment file.

## Remove

```console
server-modules remove ojuny-server-modules:yopass
```

Disable the page first and rebuild. Remove the Redis data and
`/var/lib/yopass` separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Yopass encrypts secrets in the browser; the server never sees plaintext.
