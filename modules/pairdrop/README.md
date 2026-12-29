# PairDrop

`pairdrop` is a service module for `ojuny-modular-server`. It runs PairDrop, a
WebRTC file transfer service for devices on local networks and paired devices.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `coturn`

The dependency page is installed automatically. Configure `turnUrl` with the
TURN listening URL from the coturn module and set the TURN username and
credential when transfers should be relayed across NAT.

## Install and enable

```console
server-modules install ojuny-server-modules:pairdrop
```

Enable coturn first, configure `turnUrl` when needed, then enable this page and
rebuild.

## Ports and DNS

- HTTP and WebSocket port: `3010`.
- Internal name: `pairdrop.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health path: `/`.

## Data

PairDrop is stateless on the server. Transferred files stay peer-to-peer and
are not stored on disk.

## Secrets

No secret is stored in the page or the metadata. TURN credentials are passed as
non-secret WebRTC configuration values; use a time-limited TURN credential flow
when exposing TURN beyond the local network.

## Remove

```console
server-modules remove ojuny-server-modules:pairdrop
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Transfers outside a local network require a reachable TURN server and
  firewall openings for the coturn relay ports.
