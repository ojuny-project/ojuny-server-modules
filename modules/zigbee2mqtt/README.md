# Zigbee2MQTT

`zigbee2mqtt` is a service module for `ojuny-modular-server`. It runs the
Zigbee to MQTT bridge and its web frontend.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mosquitto`

The dependency page is installed automatically. Zigbee2MQTT connects to the
local MQTT broker on port `1883` unless `mqttServer` is set.

## Integration

- `home-assistant`: MQTT discovery is enabled by default so Home Assistant
  automatically creates Zigbee devices.

## Install and enable

```console
server-modules install ojuny-server-modules:zigbee2mqtt
```

Enable the module on the installed page, set the Zigbee coordinator serial
port and rebuild.

## Ports and DNS

- Web frontend port: `8086`.
- Internal name: `zigbee2mqtt.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- MQTT broker: `mqtt://127.0.0.1:1883` by default.

## Data

Zigbee2MQTT stores its configuration, coordinator database and device state in
`/var/lib/zigbee2mqtt`.

## Secrets

The Zigbee network key is generated in `/var/lib/zigbee2mqtt` on first start
and is protected by the service user's `StateDirectory` permissions. No secret
is stored in the page, metadata or Nix store.

## Remove

```console
server-modules remove ojuny-server-modules:zigbee2mqtt
```

Disable the page first and rebuild. Remove `/var/lib/zigbee2mqtt` separately
when the bridge state is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The `zigbee2mqtt` user needs access to the configured serial device and its
  `dialout` group.
