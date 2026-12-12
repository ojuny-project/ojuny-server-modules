# Media Jellyfin

`media-jellyfin` is a service module for `ojuny-modular-server`. It runs the
Jellyfin media server and, optionally, the Seerr request manager.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `media-stack`
- `media-movies`
- `media-shows`

Missing dependency pages are installed automatically.

## Install and enable

```console
server-modules install ojuny-server-modules:media-jellyfin
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Jellyfin: `8096`, internal name `jellyfin.<server-hostname>.<domain>`.
- Seerr: `5056`, internal name `seerr.<server-hostname>.<domain>`.
- Exposure: the `media-stack` exposure value.

## Data

- Jellyfin config: `<media config root>/jellyfin/config`.
- Jellyfin data: `<media config root>/jellyfin/data`.
- Jellyfin cache: `<media root>/cache/jellyfin`.
- Seerr config: `<media config root>/seerr`.
- Bootstrap marker: `/var/lib/ojuny/jellyfin-bootstrap-complete`.

## Secrets

The Jellyfin machine account password is the generated media admin password.
The LDAP plugin configuration reads the base directory admin password from
`/var/lib/ojuny/ldap/admin-password`. Seerr stores its own state in its config
directory. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:media-jellyfin
```

Disable the page first and rebuild. Remove Seerr state separately when it is no
longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Hardware transcoding needs a device path and the matching driver.
- Seerr runs as its own OCI container and is configured by `media-stack`.
