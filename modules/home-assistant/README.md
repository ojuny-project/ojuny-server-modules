# Home Assistant

`home-assistant` is a service module for `ojuny-modular-server`. It runs the
Home Assistant home automation hub with dashboards and integrations.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:home-assistant
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8123`.
- Internal name: `homeassistant.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/manifest.json`.

Set `publicHost` when the web UI must be reachable through the public TLS
proxy. The reverse proxy forwards the trusted client address over loopback.

## Data

- `/var/lib/ojuny/homeassistant`: configuration, `.storage`, databases,
  custom components and integration state.

## Secrets

No secret is stored in the flake. User accounts, integration credentials and
the `secrets.yaml` file live in the configuration directory outside the flake.
Keep `configWritable` disabled and manage persistent secrets there.

## Remove

```console
server-modules remove ojuny-server-modules:home-assistant
```

Disable the page first and rebuild. Remove `/var/lib/ojuny/homeassistant`
separately when its data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional MQTT, Zigbee2MQTT, Z-Wave JS UI, Matter, ESPHome, Node-RED and
  Frigate integration is not configured automatically. Add package components
  through `extraComponents` when a page needs them.
