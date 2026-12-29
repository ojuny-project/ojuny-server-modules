# CommaFeed

`commafeed` is a service module for `ojuny-modular-server`. It runs the
JVM-based CommaFeed RSS reader with its embedded H2 database.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Miniflux and FreshRSS are alternative feed readers and do not need to be
enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:commafeed
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `8082`.
- Internal name: `commafeed.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

Set `publicHost` to serve a public FQDN with the public TLS certificate.

## Data

- Embedded database and state: `/var/lib/commafeed` by default.

## Secrets

The default login is CommaFeed's built-in `admin` account with the default
password until changed in the UI. Additional environment settings, including a
custom admin password, can be supplied from a file through `environmentFile`;
no secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:commafeed
```

Disable the page first and rebuild. The state directory remains on disk.

## Limits

- No backup field.
- No Docker page dependency.
- The embedded H2 database is single-node only.
