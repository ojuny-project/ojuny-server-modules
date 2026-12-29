# Avahi

`avahi` is a service module for `ojuny-modular-server`. It runs the Avahi mDNS
responder for local network discovery of printers, scanners and devices.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `cups`
- `saned`
- `home-assistant`
- `scanservjs`

## Install and enable

```console
server-modules install ojuny-server-modules:avahi
```

Enable the page and rebuild.

## Ports and DNS

- UDP port: `5353`.
- No web UI or HTTP service is registered; exposure is `local`.

## Data

Avahi has no persistent application data beyond its NixOS runtime state.

## Secrets

Avahi does not use credentials.

## Remove

```console
server-modules remove ojuny-server-modules:avahi
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Wide-area mDNS and browsing of external domains are intentionally not enabled
  by default.
