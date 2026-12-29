# Frigate

`frigate` is a service module for `ojuny-modular-server`. It runs the Frigate
NVR for camera recording and object detection.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mosquitto`

The dependency page is installed automatically. Frigate can connect to the
local MQTT broker for Home Assistant integration.

## Integration

- `go2rtc`: optional camera stream gateway.
- `home-assistant`: optional MQTT consumer.

## Install and enable

```console
server-modules install ojuny-server-modules:frigate
```

Add at least one camera on the installed page, enable the module and rebuild.
Frigate builds and validates its configuration on every rebuild.

## Ports and DNS

- Web port: `8971` (Frigate's internal unauthenticated listener remains on
  loopback port `5000`).
- Internal name: `frigate.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- Frigate state, recordings and database: `/var/lib/frigate`.
- Cache, models and stream segments: `/var/cache/frigate`.

## Secrets

Frigate generates its admin password on first start and logs it to the
journal. MQTT credentials belong in the Mosquitto configuration outside the
flake (or `services.frigate.settings.mqtt` when needed). Do not put secrets in
the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:frigate
```

Disable the page first and rebuild. Remove `/var/lib/frigate` separately when
recordings are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Video hardware acceleration depends on the host hardware and drivers.
