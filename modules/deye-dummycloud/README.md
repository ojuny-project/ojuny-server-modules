# Deye Dummycloud

`deye-dummycloud` is a service module for `ojuny-modular-server`. It runs the
local emulation service that speaks the Deye cloud protocol for supported solar
inverters and forwards telemetry to an MQTT broker.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Mosquitto is the expected MQTT broker, and Home Assistant can consume
the published inverter entities through MQTT.

## Install and enable

```console
server-modules install ojuny-server-modules:deye-dummycloud
```

Enable the module on the installed page and rebuild, then point the inverter
at this server's address.

## Ports and DNS

The service is local-only and registers port `0` without a dashboard entry. It
connects out to the configured MQTT broker URL.

## Data

No persistent application data directory is created.

## Secrets

Set `mqttUsername` for the broker account and point `mqttPasswordFile` at an
environment file containing `MQTT_PASSWORD=...`. No secret is stored in the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:deye-dummycloud
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Only inverter models supported by the upstream deye-dummycloud project work.
