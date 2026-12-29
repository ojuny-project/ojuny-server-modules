# Grocy

`grocy` is a service module for `ojuny-modular-server`. It runs Grocy for
chores, stock, shopping lists and meal planning.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:grocy
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `8086`.
- Internal name: `grocy.<server-hostname>.<domain>`.
- Exposure: `proxy` through the reverse proxy.

Set `publicHost` to serve a public FQDN with the public TLS certificate.

## Data

- `/var/lib/ojuny/grocy`: SQLite database, storage files, plugins and view
  cache.

## Secrets

No secret is stored in the flake. Change the initial Grocy administrator
credentials after first login.

## Remove

```console
server-modules remove ojuny-server-modules:grocy
```

Disable the page first and rebuild. Remove `/var/lib/ojuny/grocy` separately
when its data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Homebox and Home Assistant integration is not configured
  automatically.
