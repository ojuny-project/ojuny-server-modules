# Mainsail

`mainsail` is a service module for `ojuny-modular-server`. It runs Mainsail as a
Klipper control web frontend proxied to Moonraker.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `moonraker`

The dependency page is installed automatically. Mainsail proxies API and
WebSocket requests to the local Moonraker service.

## Install and enable

```console
server-modules install ojuny-server-modules:mainsail
```

Enable Moonraker and Mainsail on their pages and rebuild.

## Ports and DNS

- Port: `8084`.
- Internal name: `mainsail.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

Mainsail is a static frontend with no persistent data of its own. Printer
configuration and history live in Klipper and Moonraker.

## Secrets

No secret is stored in the page or metadata. Access control is provided by the
reverse proxy and Moonraker authorization settings.

## Remove

```console
server-modules remove ojuny-server-modules:mainsail
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Mainsail serves static assets through nginx and requires Moonraker to be
  enabled for printer control.
