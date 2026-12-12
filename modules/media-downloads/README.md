# Media downloads

`media-downloads` is a service module for `ojuny-modular-server`. It runs
qBittorrent as the download client for the media stack.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `media-stack`

The dependency page is installed automatically.

## Install and enable

```console
server-modules install ojuny-server-modules:media-downloads
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- WebUI port: `8080`.
- Internal name: `qbt.<server-hostname>.<domain>`.
- Exposure: `proxy`, LAN-only.

## Data

- Profile directory: `/var/lib/ojuny/qbittorrent`.
- Password environment file: `/var/lib/ojuny/qbittorrent/admin.env`.

## Secrets

`ojuny-qbittorrent-secrets.service` generates `QBITTORRENT_PASSWORD` and writes
the matching PBKDF2 hash into the qBittorrent configuration. No password is
stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:media-downloads
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The shared media paths come from `media-stack`.
