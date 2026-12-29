# Coturn

`coturn` is a service module for `ojuny-modular-server`. It runs a TURN and
STUN relay with TURN REST shared-secret authentication for Matrix, Nextcloud
Talk, PairDrop and Headscale clients.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Nextcloud Talk signaling, Matrix homeservers, PairDrop and Headscale can
all consume the same TURN listener and shared secret file.

## Install and enable

```console
server-modules install ojuny-server-modules:coturn
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- TURN/STUN listener: `3478` UDP and TCP.
- TLS/DTLS listener: `5349` when a certificate and key are configured.
- Relay range: `49152-65535` UDP and TCP by default.
- DNS label: `coturn`.
- Exposure: `direct` by default; `local` keeps the firewall closed.

## Data

- Shared TURN REST secret: `/var/lib/ojuny/coturn/turn-secret`.
- No persistent database is used.

## Secrets

`ojuny-coturn-secret.service` generates a 32-byte hex secret in the configured
`authSecretFile` when `generateSecret` is true. Consumers derive short-lived
TURN credentials from this file. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:coturn
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- TLS and DTLS stay disabled until both `certFile` and `pkeyFile` are set.
