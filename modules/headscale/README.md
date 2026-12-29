# Headscale

`headscale` is a service module for `ojuny-modular-server`. It runs a
self-hosted Headscale control server for Tailscale-compatible clients.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Headscale uses the shared
PostgreSQL instance with peer authentication.

## Install and enable

```console
server-modules install ojuny-server-modules:headscale
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8087`.
- Internal name: `headscale.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/health`.

Tailscale clients connect to `serverUrl`. Set `publicHost` or `serverUrl` when
clients must reach the control server from outside the internal network.
MagicDNS uses `baseDomain`, which defaults to `tailnet.<domain>`.

## Data

- `/var/lib/headscale`: node keys, DERP keys, SQLite files and runtime state.
- PostgreSQL database: `headscale`.

## Secrets

No secret is stored in the flake. The database uses local peer authentication.
When OIDC is configured, store the client secret in a file outside the flake
and set `oidcClientSecretFile`.

## Remove

```console
server-modules remove ojuny-server-modules:headscale
```

Disable the page first and rebuild. Remove the PostgreSQL database and
`/var/lib/headscale` separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Upstream Headscale recommends SQLite; this module follows the planned shared
  PostgreSQL dependency.
- Optional Headplane, Keycloak and Authelia integration is not configured
  automatically.
