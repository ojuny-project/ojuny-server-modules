# Airsonic

`airsonic` is a service module for `ojuny-modular-server`. It runs the Java
Airsonic Subsonic-compatible music streaming server against a shared music
library.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`

The default `music_dir` matches the `media-stack` music library path
`/var/lib/ojuny/media/music`. When the `media` group exists, the Airsonic user
is added to it.

## Install and enable

```console
server-modules install ojuny-server-modules:airsonic
```

Enable the page and rebuild. Add the configured music directory as a media
folder inside Airsonic.

## Ports and DNS

- Port: `4040`.
- Internal name: `airsonic.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Airsonic configuration and metadata: `/var/lib/ojuny/airsonic`.
- Music library: `/var/lib/ojuny/media/music` by default.

## Secrets

Airsonic stores its own user passwords in its database. The module generates no
password in Nix; change the default Airsonic admin credentials after first
login.

## Remove

```console
server-modules remove ojuny-server-modules:airsonic
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The Java heap size is bounded by `max_memory` (512 MB by default).
