# NetBird

`netbird` is a service module for `ojuny-modular-server`. It runs the
self-hosted NetBird control stack (management service, signal service,
dashboard and optional coturn) behind the reverse proxy and can optionally run
a local NetBird client daemon.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

The control stack uses the packaged NetBird services and is designed to connect
to an OIDC provider from the optional `keycloak` or `authelia` modules.

## Install and enable

```console
server-modules install ojuny-server-modules:netbird
```

Set `oidcIssuer` to the OIDC issuer URL, enable the module on the installed page
and rebuild. Register the NetBird client ID and audience in your identity
provider with the redirect URL for `https://<host_name>.<domain>`.

## Ports and DNS

- Web endpoint: `8090` on loopback, served through nginx and the core proxy.
- Management API: internal port `8011`.
- Signal service: internal port `8012`.
- TURN: UDP/TCP port `3478` plus the coturn relay range when bundled coturn is
  enabled.
- Optional local client: WireGuard UDP port `51820`.
- Internal name: `netbird.<server-hostname>.<domain>`.

## Data

- NetBird management data: `/var/lib/netbird-mgmt`.
- Coturn runtime configuration: `/run/coturn/turnserver.cfg`.
- Local client state: `/var/lib/netbird` when the local client is enabled.
- Generated server secrets: `/var/lib/ojuny/netbird`.

## Secrets

`ojuny-netbird-secrets.service` generates the datastore encryption key, TURN
shared secret and TURN password in `/var/lib/ojuny/netbird` with mode `0600`
when they are missing. The optional client setup key is read from
`setupKeyFile` outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:netbird
```

Disable the page first and rebuild. Disconnect clients before removing the
management data directory.

## Limits

- No backup field.
- No Docker page dependency.
- The module requires an OIDC provider; local-only sign-in is not implemented.
- Bundled coturn conflicts with another coturn service on the same host; set
  `coturnEnable = false` when the shared `coturn` module manages the port.
