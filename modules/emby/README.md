# Emby

`emby` is a service module for `ojuny-modular-server`. It runs the OCI-only
proprietary Emby media server with its own Docker container declaration.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. When `media-stack` is enabled, the media library root and configuration
directory default to the media stack paths. Plex and Jellyfin are alternative
media servers.

## Install and enable

```console
server-modules install ojuny-server-modules:emby
```

Enable the module on the installed page and rebuild. Complete Emby's first-run
setup in the web interface.

## Ports and DNS

- HTTP port: `8096` on loopback by default.
- Internal name: `emby.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, or `direct`.

## Data

- Emby configuration: `/var/lib/ojuny/emby`, or
  `<media config root>/emby` when the media stack is enabled.
- Media library: mounted read-only at `/media` from the media root.

## Secrets

Emby keeps its own account and API credentials in its configuration
directory. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:emby
```

Disable the page first and rebuild. The configuration directory remains on
disk.

## Limits

- No backup field.
- No Docker page dependency; the module declares its own OCI container.
- Uses the proprietary upstream Emby image and requires accepting its license.
