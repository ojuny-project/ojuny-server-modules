# Audiobookshelf

`audiobookshelf` is a service module for `ojuny-modular-server`. It runs the
Audiobookshelf audiobook and podcast library server.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`

The module creates a shared library directory at
`/var/lib/ojuny/media/audiobooks` by default and adds the Audiobookshelf user
to the `media` group.

## Install and enable

```console
server-modules install ojuny-server-modules:audiobookshelf
```

Enable the page and rebuild. Add the library directory in the Audiobookshelf
web UI.

## Ports and DNS

- Port: `8000`.
- Internal name: `audiobookshelf.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Configuration and metadata: `/var/lib/audiobookshelf` by default.
- Shared audiobook and podcast library:
  `/var/lib/ojuny/media/audiobooks`.

## Secrets

Audiobookshelf uses its own local user accounts. No secret is stored in the
page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:audiobookshelf
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
