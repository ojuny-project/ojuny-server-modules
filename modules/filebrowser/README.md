# FileBrowser

`filebrowser` is a service module for `ojuny-modular-server`. It runs
FileBrowser as a browser-based file manager for an existing directory on the
server.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `sftpgo`: optional SFTP/WebDAV transfer server over the same files.
- `dufs`: optional lightweight file server alternative.

## Install and enable

```console
server-modules install ojuny-server-modules:filebrowser
```

Enable the module on the installed page and rebuild. Change the administrator
password after the first sign-in.

## Ports and DNS

- Web port: `8090`.
- Internal name: `filebrowser.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Managed files: `/var/lib/ojuny/filebrowser/files` (configurable with `root_dir`).
- Bolt database: `/var/lib/ojuny/filebrowser/database.db`.

## Secrets

FileBrowser stores user credentials and its signing key in its bolt database.
No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:filebrowser
```

Disable the page first and rebuild. Remove the data directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The service user owns its configured root directory.
