# Matter server

`matter-server` is a service module for `ojuny-modular-server`. It runs the
Python Matter controller service used by Home Assistant and compatible
controllers to commission and control Matter devices.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Add the Home Assistant page separately and point its Matter integration
at this service.

## Install and enable

```console
server-modules install ojuny-server-modules:matter-server
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- WebSocket API port: `5580` by default.
- Internal name: `matter.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.
- Home Assistant connects to `ws://<host>:5580/ws`.

## Data

- State directory: `/var/lib/matter-server`.
- Fabric credentials, certificates and OTA metadata stay inside the state
  directory.

## Secrets

No secret is stored in the page. Fabric credentials are created during Matter
commissioning and remain in the state directory.

## Remove

```console
server-modules remove ojuny-server-modules:matter-server
```

Disable the page first and rebuild. Removing `/var/lib/matter-server` loses the
commissioned Matter fabric.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not commission devices; use a Matter controller or Home
  Assistant.
- Thread and Bluetooth adapters are managed outside this module.
