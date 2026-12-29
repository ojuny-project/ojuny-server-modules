# ESPHome

`esphome` is a service module for `ojuny-modular-server`. It runs the ESPHome
Device Builder dashboard and firmware compiler with its state under
`/var/lib/esphome`.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Home Assistant can adopt ESPHome devices once they are flashed, and
Mosquitto can provide MQTT for ESPHome nodes that publish to it.

## Install and enable

```console
server-modules install ojuny-server-modules:esphome
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Dashboard port: `6052`.
- Remote build port: `6055`.
- Internal name: `esphome.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, or `direct`.

## Data

- ESPHome device configurations and PlatformIO cache: `/var/lib/esphome`.

## Secrets

Set `environmentFile` to a systemd environment file containing the ESPHome
dashboard password settings. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:esphome
```

Disable the page first and rebuild. The state directory remains on disk.

## Limits

- No backup field.
- No Docker page dependency.
- Serial devices must match the allowed device list and are accessed through
  the `dialout` group.
