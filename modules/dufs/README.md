# Dufs

`dufs` is a service module for `ojuny-modular-server`. It runs the small Rust
file server with upload, deletion, search and WebDAV support.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Sftpgo and Filebrowser are alternative file managers and can point at
the same served directory.

## Install and enable

```console
server-modules install ojuny-server-modules:dufs
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `5000`.
- Internal name: `dufs.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, or `direct`.

## Data

- Default served directory: `/var/lib/dufs`, created automatically by the
  service.
- Any custom `servePath` must already exist and be readable by the `dufs`
  user and group.

## Secrets

Authentication is optional. Put `DUFS_AUTH` in the file selected by
`environmentFile`; no credential is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:dufs
```

Disable the page first and rebuild. Served files remain on disk.

## Limits

- No backup field.
- No Docker page dependency.
- Write access is granted to the configured serve directory only.
