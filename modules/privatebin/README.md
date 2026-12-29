# PrivateBin

`privatebin` is a service module for `ojuny-modular-server`. It runs PrivateBin
behind nginx with filesystem storage by default and optional shared Redis
storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `yopass`
- `microbin`
- `redis` for optional shared paste storage.

## Install and enable

```console
server-modules install ojuny-server-modules:privatebin
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `8087`.
- Internal name: `pastebin.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- State directory: `/var/lib/ojuny/privatebin`.
- Filesystem storage keeps pastes, traffic data and purge state under that
  directory.

## Secrets

PrivateBin stores encrypted paste data; no decryption key is stored on the
server. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:privatebin
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Redis storage requires the shared `redis` module to be enabled.
