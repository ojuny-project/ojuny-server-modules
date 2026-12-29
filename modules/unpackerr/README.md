# Unpackerr

`unpackerr` is a service module for `ojuny-modular-server`. It watches completed
downloads and extracts archives for the media automation stack.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `media-stack`: when enabled, Unpackerr reads the shared download root,
  configuration root and enabled Radarr, Sonarr and Lidarr services.
- `media-downloads`: writes completed downloads to the same media download root.

When no *arr application from `media-stack` is enabled, Unpackerr watches the
configured download root directly.

## Install and enable

```console
server-modules install ojuny-server-modules:unpackerr
```

Enable the module on the installed page and rebuild.

## Ports and DNS

Unpackerr runs without a web server or network listener. It registers
`expose = "local"` with `port = 0`, so the dashboard, DNS and proxy do not
publish it.

## Data

- Extraction state: the `services.unpackerr` default state directory.
- Watched downloads: the `media-stack` download root, or `download_root` when
  the media stack is not configured.
- Extracted *arr API key files: `/var/lib/ojuny/unpackerr/keys`.

## Secrets

`ojuny-unpackerr-keys.service` extracts the Radarr, Sonarr and Lidarr API keys
from their `config.xml` files into `/var/lib/ojuny/unpackerr/keys`. Unpackerr
reads those key files through its `filepath:` secret syntax. No API key is
stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:unpackerr
```

Disable the page first and rebuild. Remove `/var/lib/ojuny/unpackerr` separately
when it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Unpackerr needs file ownership and permissions that let the `unpackerr` user
  read and replace completed downloads.
