# Spoolman

`spoolman` is a service module for `ojuny-modular-server`. It runs Spoolman,
the filament spool inventory and usage tracker for 3D printing, behind the
reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

Browsers and printer interfaces such as `moonraker` and `klipper` can connect
to the Spoolman HTTP API.

## Install and enable

```console
server-modules install ojuny-server-modules:spoolman
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback HTTP port: `7912`.
- Internal name: `spoolman.<server-hostname>.<domain>`.
- Exposure: `proxy` through the reverse proxy.

## Data

- Spoolman stores its SQLite database and data under `/var/lib/spoolman`.
- Prometheus metrics can be enabled with `metricsEnabled`.

## Secrets

No secret is stored in the page or the metadata. Spoolman has no built-in
authentication and is reachable only through the reverse proxy.

## Remove

```console
server-modules remove ojuny-server-modules:spoolman
```

Disable the page first and rebuild. Remove `/var/lib/spoolman` separately when
the spool inventory is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- An external PostgreSQL database is not configured by this module.
