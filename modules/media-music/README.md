# Media music

`media-music` is a service module for `ojuny-modular-server`. It runs Lidarr for
music management inside the media stack.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `media-stack`

## Install and enable

```console
server-modules install ojuny-server-modules:media-music
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8686`.
- Internal name: `lidarr.<server-hostname>.<domain>`.
- Exposure: the `media-stack` exposure value.

## Data

Configuration and metadata live in `<media config root>/lidarr`. The music
library lives in `<media root>/music`.

## Secrets

Lidarr is local-only behind the proxy and does not store a password in the
flake. The provisioning service reads the Lidarr API key from its data
directory.

## Remove

```console
server-modules remove ojuny-server-modules:media-music
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Paths come from `media-stack`.
