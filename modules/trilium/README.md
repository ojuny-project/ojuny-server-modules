# Trilium

`trilium` is a service module for `ojuny-modular-server`. It runs the Trilium
hierarchical note-taking server and exposes its web interface through the
reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `memos` and `silverbullet` are alternative note-taking services.

## Install and enable

```console
server-modules install ojuny-server-modules:trilium
```

Enable the module on the installed page and rebuild. Create the initial
application password through the Trilium setup flow on first access.

## Ports and DNS

- Loopback HTTP port: `8088`.
- Internal name: `trilium.<server-hostname>.<domain>`.
- Exposure: `proxy` through the reverse proxy.

## Data

- Data directory: `/var/lib/ojuny/trilium`.
- The note database `document.db` and generated configuration live in the data
  directory.

## Secrets

No secret is stored in the page or the metadata. Trilium keeps application
passwords and document encryption keys in its data directory. Supply an
environment file outside the flake with `environmentFile` for extra settings.

## Remove

```console
server-modules remove ojuny-server-modules:trilium
```

Disable the page first and rebuild. Remove the data directory separately when
the note tree is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not configure a separate sync server or external storage.
