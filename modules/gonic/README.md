# Gonic

`gonic` is a service module for `ojuny-modular-server`. It runs the
lightweight Subsonic-compatible music streaming server.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:gonic
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `4747`.
- Internal name: `gonic.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Music library: `/var/lib/ojuny/media/music` by default, matching the media
  stack library root.
- Podcasts: `/var/lib/ojuny/media/podcasts`.
- Playlists: `/var/lib/ojuny/gonic/playlists`.
- Cache: `/var/lib/ojuny/gonic/cache`.

Override the paths on the page when using a different media location.

## Secrets

No secret is stored in the flake. Create Subsonic users and manage transcoding
settings through Gonic.

## Remove

```console
server-modules remove ojuny-server-modules:gonic
```

Disable the page first and rebuild. The music library is shared and should not
be removed with the service.

## Limits

- No backup field.
- No Docker page dependency.
- The default music path matches `media-stack`, but the media stack page is not
  required and no automatic integration is performed.
