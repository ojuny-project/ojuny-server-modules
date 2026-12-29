# Tdarr

`tdarr` is a service module for `ojuny-modular-server`. It runs the Tdarr
transcoding server together with a local processing node and exposes the web UI
through the service registry.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `media-stack`, `media-jellyfin` and `plex` supply the media library and
  playback environment that Tdarr improves.

## Install and enable

```console
server-modules install ojuny-server-modules:tdarr
```

Enable the module on the installed page and rebuild. Configure libraries,
plugins and workers in the Tdarr web UI.

## Ports and DNS

- Web UI port: `8265`, internal name `tdarr.<server-hostname>.<domain>`,
  exposure `proxy` or `direct`.
- Server API and node port: `8266` on loopback.

## Data

- Tdarr state: `/var/lib/ojuny/tdarr`.
- Media library path visible to the node: `/var/lib/ojuny/media` by default.
  Point `libraryDir` at the actual media root, such as the `media-stack` root.

## Secrets

No secret is stored in the page or the metadata. Library access uses local
filesystem permissions; authentication is configured inside Tdarr.

## Remove

```console
server-modules remove ojuny-server-modules:tdarr
```

Disable the page first and rebuild. Remove the data directory separately when
transcoding history and plugin configuration are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module runs one local node; additional remote nodes are configured in
  Tdarr.
