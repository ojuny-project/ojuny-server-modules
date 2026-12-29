# Domoticz

`domoticz` is a service module for `ojuny-modular-server`. It runs Domoticz as
a lightweight home automation hub with its web interface.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Mosquitto can provide MQTT device integration, and Home Assistant is an
alternative home automation hub.

## Install and enable

```console
server-modules install ojuny-server-modules:domoticz
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `8080`.
- Internal name: `domoticz.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, or `direct`.

## Data

- Application state and database: `/var/lib/domoticz` through the systemd
  `StateDirectory`.

## Secrets

Domoticz manages its own user accounts and local API keys in its database. No
secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:domoticz
```

Disable the page first and rebuild. The state directory remains on disk.

## Limits

- No backup field.
- No Docker page dependency.
- Hardware controllers and MQTT devices are configured in the Domoticz UI.
