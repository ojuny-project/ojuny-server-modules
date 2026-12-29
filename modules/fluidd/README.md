# Fluidd

`fluidd` is a service module for `ojuny-modular-server`. It serves the Fluidd
web frontend for an existing Moonraker and Klipper installation.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `moonraker`

The dependency page is installed automatically. Moonraker must be enabled for
Fluidd to start.

## Integration

- `klipper`: optional printer firmware host.
- `spoolman`: optional filament inventory manager.

## Install and enable

```console
server-modules install ojuny-server-modules:fluidd
```

Enable Moonraker first, then enable Fluidd on its page and rebuild.

## Ports and DNS

- Web port: `8093`.
- Internal name: `fluidd.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

Fluidd is a static frontend; printer configuration lives in the Moonraker data
directory.

## Secrets

No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:fluidd
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Moonraker provides the API and websocket upstream.
