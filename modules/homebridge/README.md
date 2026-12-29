# Homebridge

`homebridge` is a service module for `ojuny-modular-server`. It runs Homebridge
to bridge non-HomeKit smart devices into Apple HomeKit.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:homebridge
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web UI port: `8581`.
- HomeKit bridge HAP port: `51826`.
- Internal name: `homebridge.<server-hostname>.<domain>`.
- Exposure: `direct` by default, or `proxy` through the reverse proxy.

The module opens the Homebridge UI port, bridge port and mDNS port `5353/udp`
in the firewall so HomeKit discovery and pairing work on the local network.

## Data

- `/var/lib/ojuny/homebridge`: Homebridge configuration, cached accessories and
  plugin state.
- `/var/lib/ojuny/homebridge/node_modules`: installed plugins.

## Secrets

No secret is stored in the flake. The HomeKit pairing PIN, bridge username and
plugin credentials live in the Homebridge configuration and UI data.

## Remove

```console
server-modules remove ojuny-server-modules:homebridge
```

Disable the page first and rebuild. Unpair the bridge from Apple Home first,
then remove `/var/lib/ojuny/homebridge` separately.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Home Assistant and Mosquitto integration is not configured
  automatically.
