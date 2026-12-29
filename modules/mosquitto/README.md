# Mosquitto

`mosquitto` is a service module for `ojuny-modular-server`. It runs the shared
Mosquitto MQTT broker for home automation and telemetry modules.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Home automation, bridge, energy, and NVR modules depend on this shared
broker.

## Install and enable

```console
server-modules install ojuny-server-modules:mosquitto
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- MQTT TCP port: `1883` on `127.0.0.1` by default.
- Exposure: `local`. Set `listen_address = "0.0.0.0"` when LAN devices connect
  directly and open the port in the network firewall separately.
- The broker has no web UI.

## Data

- Broker data directory: `/var/lib/mosquitto`.
- Generated password file: `/var/lib/ojuny/mosquitto/password`.

## Secrets

`ojuny-mosquitto-secrets.service` generates a random password for the `ojuny`
user when the password file is missing. Print it with
`sudo cat /var/lib/ojuny/mosquitto/password`. Set `generate_password = false`
to supply the password file from outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:mosquitto
```

Disable the page first and rebuild. Remove `/var/lib/mosquitto` and the password
file separately when the broker is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Only one broker user is declared by the page; add listeners or bridges through
  `services.mosquitto` when needed.
- WebSocket listeners and TLS certificates are not configured.
