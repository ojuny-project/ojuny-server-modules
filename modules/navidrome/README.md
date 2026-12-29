# Navidrome

`navidrome` is a service module for `ojuny-modular-server`. It runs Navidrome,
a Subsonic-compatible music streaming server for large libraries.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `media-stack` module shares the default music folder at
`/var/lib/ojuny/media/music`.

## Install and enable

```console
server-modules install ojuny-server-modules:navidrome
```

Enable the module on the installed page and rebuild. Create the first
administrator account in the web UI on first visit.

## Ports and DNS

- HTTP port: `4533`.
- Internal name: `navidrome.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Navidrome listens on loopback in proxy mode. The health check uses `/ping`.

## Data

- Music library: `musicFolder`, defaulting to
  `/var/lib/ojuny/media/music`.
- Database and cache: `<dataDir>/data` and `<dataDir>/cache`, defaulting to
  `/var/lib/ojuny/navidrome/data` and `/var/lib/ojuny/navidrome/cache`.

## Secrets

The web login is stored in Navidrome's own database. Optional `ND_*` values
such as Last.fm API keys belong in `environmentFile` outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:navidrome
```

Disable the page first and rebuild. Remove the data directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The music folder is read-only to the service.
