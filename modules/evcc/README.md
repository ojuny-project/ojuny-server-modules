# EVCC

`evcc` is a service module for `ojuny-modular-server`. It runs EVCC, the
solar-aware EV charge controller and home energy manager, with its local web
interface behind the core proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `mosquitto`: optional MQTT broker. Enable the generated MQTT settings to
  publish charging state and integrate with Home Assistant.
- `home-assistant`: optional consumer of the MQTT topics.

## Install and enable

```console
server-modules install ojuny-server-modules:evcc
```

Enable the module on the installed page and rebuild. Add meters, chargers,
vehicles and loadpoints through `ojuny.evcc.settings`.

## Ports and DNS

- Web port: `7070`.
- Internal name: `evcc.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

EVCC state lives in the service state directory managed by `services.evcc`
under `/var/lib/evcc`.

## Secrets

Put credentials such as vehicle or meter passwords in an environment file
referenced by `environment_file` and use `${VARIABLE}` placeholders in
`settings`. Do not put secrets in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:evcc
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Charger, meter and vehicle hardware configuration is site-specific.
