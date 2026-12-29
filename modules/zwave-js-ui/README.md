# Z-Wave JS UI

`zwave-js-ui` is a service module for `ojuny-modular-server`. It runs the
Z-Wave JS web control UI, the Z-Wave driver and the MQTT integration.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mosquitto`

The dependency page is installed automatically. Z-Wave JS UI connects to the
local MQTT broker on port `1883` unless overridden.

## Integration

- `home-assistant`: MQTT discovery can publish Z-Wave devices to Home
  Assistant through the configured broker.

## Install and enable

```console
server-modules install ojuny-server-modules:zwave-js-ui
```

Enable the module on the installed page, set the Z-Wave controller serial port
and rebuild.

## Ports and DNS

- Web UI port: `8091`.
- Internal name: `zwave.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- MQTT broker: `127.0.0.1:1883` by default.

## Data

Z-Wave JS UI stores its settings, Z-Wave driver cache and node data in
`/var/lib/zwave-js-ui`.

## Secrets

MQTT credentials and other secrets can be supplied through the systemd
environment file configured by `mqttEnvironmentFile`, for example
`MQTT_USERNAME` and `MQTT_PASSWORD`. No secret is stored in the page, metadata
or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:zwave-js-ui
```

Disable the page first and rebuild. Remove `/var/lib/zwave-js-ui` separately
when the controller data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The service user needs access to the configured serial device and its
  `dialout` group.
