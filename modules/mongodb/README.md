# MongoDB

`mongodb` is a service module for `ojuny-modular-server`. It runs the shared
MongoDB document database host on loopback for modules that need it.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Modules such as log analysis and AI chat services depend on this shared
database host.

## Install and enable

```console
server-modules install ojuny-server-modules:mongodb
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- TCP port: `27017` on `127.0.0.1` by default.
- Exposure: `local`. The database is not published by the reverse proxy.

## Data

- Database directory: `/var/lib/mongodb`.

## Secrets

Authentication is disabled by default for loopback-only use. Enable
`enable_auth` and set `root_password_file` to a root-only file containing the
initial root password to enable MongoDB authentication. No password is stored
in the page.

## Remove

```console
server-modules remove ojuny-server-modules:mongodb
```

Disable the page first and rebuild. Remove `/var/lib/mongodb` separately when
the data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Replica sets and sharding are not configured.
- The module does not create application users beyond the initial root user.
