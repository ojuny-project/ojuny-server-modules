# Media shows

`media-shows` is a service module for `ojuny-modular-server`. It runs Sonarr for
television management inside the media stack.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `media-stack`

## Install and enable

```console
server-modules install ojuny-server-modules:media-shows
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8989`.
- Internal name: `sonarr.<server-hostname>.<domain>`.
- Exposure: the `media-stack` exposure value.

## Data

Configuration and metadata live in `<media config root>/sonarr`. The television
library lives in `<media root>/tv`.

## Secrets

Sonarr is local-only behind the proxy and does not store a password in the
flake. The provisioning service reads the Sonarr API key from its data
directory.

## Remove

```console
server-modules remove ojuny-server-modules:media-shows
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Paths come from `media-stack`.
