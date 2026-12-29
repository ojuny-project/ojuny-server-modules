# Node-RED

`node-red` is a service module for `ojuny-modular-server`. It runs Node-RED as
a visual flow automation service that can connect to Home Assistant, MQTT and
other local integrations.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `home-assistant` and `mosquitto` modules provide common
flow targets such as the Home Assistant API and MQTT broker.

## Install and enable

```console
server-modules install ojuny-server-modules:node-red
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Editor and HTTP port: `1880`.
- Internal name: `node-red.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Node-RED listens on loopback in proxy mode. Add the Home Assistant URL and MQTT
broker address in the Node-RED palette or in your flow settings.

## Data

- Flows, credentials and local nodes: `dataDir`, defaulting to
  `/var/lib/ojuny/node-red`.

## Secrets

Flow credentials are stored in Node-RED's own encrypted credential file in
`dataDir`. No secret is stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:node-red
```

Disable the page first and rebuild. Remove the data directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The default configuration has no editor password; enable the reverse proxy
  for LAN-only access and configure Node-RED admin authentication for shared
  networks.
