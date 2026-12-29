# Calibre-Web

`calibre-web` is a service module for `ojuny-modular-server`. It runs
Calibre-Web as a web frontend for browsing, converting and downloading books
from an existing Calibre library.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. When `media-stack` is installed and enabled, the library defaults to
`<media root>/books`. Readarr can point at the same library directory.

## Install and enable

```console
server-modules install ojuny-server-modules:calibre-web
```

Create or point `library_dir` at a directory containing a Calibre
`metadata.db`, then enable the page and rebuild.

## Ports and DNS

- Loopback port: `8083`.
- Internal name: `books.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

Set `publicHost` to serve a public FQDN with the public TLS certificate.

## Data

- Calibre-Web state: `/var/lib/ojuny/calibre-web`.
- Library: the configured `library_dir`; it must be writable by the
  `calibre-web` user when uploads or conversion are enabled.
- Calibre-Web does not create an empty library automatically.

## Secrets

No secret is stored in the page or the metadata. The first administrator login
uses Calibre-Web's local account store.

## Remove

```console
server-modules remove ojuny-server-modules:calibre-web
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The library directory must already contain a valid Calibre database.
