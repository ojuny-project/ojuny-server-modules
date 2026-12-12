# Media rescan

`media-rescan` is a service module for `ojuny-modular-server`. It periodically
re-searches monitored media that is missing on disk, with per-item backoff.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `media-stack`
- `media-movies`
- `media-shows`
- `media-music`

Missing dependency pages are installed automatically.

## Install and enable

```console
server-modules install ojuny-server-modules:media-rescan
```

Enable the module on the installed page and rebuild.

## Ports and DNS

The module has no network port. It registers `expose = "local"` with `port = 0`,
so the dashboard, DNS and proxy do not publish it.

## Data

- Rescan state: `/var/lib/ojuny/media-rescan-state.json`.
- API keys are read from the Sonarr and Radarr data directories under the
  media config root.

## Secrets

No secret is stored in the page or the metadata. The module reads the *arr API
keys from their data directories.

## Remove

```console
server-modules remove ojuny-server-modules:media-rescan
```

Disable the page first and rebuild. Remove the state file separately when it is
no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The timer only searches items that are already monitored.
- Lidarr is installed as a dependency but the rescan passes cover Sonarr and
  Radarr.
