# SFTPGo

`sftpgo` is a service module for `ojuny-modular-server`. It runs SFTPGo with a
SQLite data provider and enables the web admin, SFTP, WebDAV and optional FTP
listeners.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `filebrowser` and `dufs` are alternative web file managers.

## Install and enable

```console
server-modules install ojuny-server-modules:sftpgo
```

Enable the module on the installed page and rebuild. Create the first
administrator account in the SFTPGo setup flow or through its CLI.

## Ports and DNS

- Web admin and web client: `8082`, internal name
  `sftpgo.<server-hostname>.<domain>`, exposure `proxy` or `direct`.
- SFTP: `2022` on `0.0.0.0`.
- WebDAV: `10080`; set `webdavPort = 0` to disable.
- FTP: disabled by default with port `0`; set `ftpPort` to enable.

## Data

- Data directory: `/var/lib/sftpgo`.
- SQLite database: `/var/lib/sftpgo/sftpgo.db`.
- Shared file roots are configured as SFTPGo folders and stay outside the
  flake.

## Secrets

No secret is stored in the page or the metadata. SFTPGo stores password hashes
in its own database; user SSH keys and credentials stay in the data directory.

## Remove

```console
server-modules remove ojuny-server-modules:sftpgo
```

Disable the page first and rebuild. Remove `/var/lib/sftpgo` separately when
its configuration and user database are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- External databases and object storage backends are not configured.
