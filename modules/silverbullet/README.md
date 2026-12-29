# SilverBullet

`silverbullet` is a service module for `ojuny-modular-server`. It runs the
SilverBullet Markdown knowledge base against a filesystem space and exposes it
through the reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `memos` and `trilium` are alternative note-taking services.

## Install and enable

```console
server-modules install ojuny-server-modules:silverbullet
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback HTTP port: `3001`.
- Internal name: `silverbullet.<server-hostname>.<domain>`.
- Exposure: `proxy` through the reverse proxy.

## Data

- Space directory: `/var/lib/silverbullet`.
- Markdown pages and configuration live as plain files in the space directory.

## Secrets

No secret is stored in the page or the metadata. Supply an environment file
outside the flake with `SB_USER=user:password` or `SB_AUTH_TOKEN=...` when
authentication is needed and point `envFile` at it.

## Remove

```console
server-modules remove ojuny-server-modules:silverbullet
```

Disable the page first and rebuild. Remove the space directory separately when
its notes are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not manage external object storage or sync services.
