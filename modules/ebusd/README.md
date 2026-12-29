# ebusd

`ebusd` is a service module for `ojuny-modular-server`. It runs the ebusd
daemon for local eBUS heating systems and publishes values over MQTT.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Mosquitto is the expected MQTT broker, and Home Assistant can consume
the generated MQTT discovery topics.

## Install and enable

```console
server-modules install ojuny-server-modules:ebusd
```

Set `device` to the connected eBUS adapter, enable the module on its page and
rebuild.

## Ports and DNS

- ebusd TCP/HTTP port: `8888`.
- The service is local-only and registers without a dashboard entry.
- MQTT connects out to the configured broker host and port.

## Data

ebusd loads CSV definitions from `configpath` and keeps no local database.

## Secrets

Set `mqtt.username` for the broker account and point `mqtt.passwordFile` at an
environment file containing `EBUSD_MQTT_PASSWORD=...`. No secret is stored in
the page or flake.

## Remove

```console
server-modules remove ojuny-server-modules:ebusd
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The serial device must be accessible to the `dialout` group.
