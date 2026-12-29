# Resilio Sync

`resilio-sync` is a service module for `ojuny-modular-server`. It runs the
unfree Resilio Sync daemon and its web UI as a continuous file synchronization
alternative to Syncthing.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `syncthing`
- `seafile`

## Install and enable

```console
server-modules install ojuny-server-modules:resilio-sync
```

Enable the module on the installed page and rebuild. Resilio Sync is unfree, so
the server configuration must allow unfree packages.

## Ports and DNS

- Web UI port: `9000`.
- Internal name: `resilio.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.
- Peer listening port defaults to `0`, which selects a random port.

## Data

- Sync database and configuration: `/var/lib/ojuny/resilio-sync`.
- Sync folders root: `/var/lib/ojuny/sync`.

## Secrets

Sync folder secrets are managed through the Resilio Sync web UI or folder
configuration and are not stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:resilio-sync
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The Resilio Sync package is proprietary and unfree.
