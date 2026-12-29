# Homebox

`homebox` is a service module for `ojuny-modular-server`. It runs Homebox for
household inventory and asset tracking.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Homebox uses the shared
PostgreSQL instance with peer authentication.

## Install and enable

```console
server-modules install ojuny-server-modules:homebox
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `7745`.
- Internal name: `homebox.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/api/v1/status`.

Set `publicHost` when the inventory UI must be reachable through the public TLS
proxy.

## Data

- `/var/lib/homebox`: attachments and runtime state.
- `/var/lib/homebox/api-pepper-secret`: generated API key pepper.
- PostgreSQL database: `homebox`.

## Secrets

The upstream service setup generates the API key pepper in
`/var/lib/homebox/api-pepper-secret` with restrictive permissions. No secret is
stored in the flake. User accounts and registration settings live in Homebox.

## Remove

```console
server-modules remove ojuny-server-modules:homebox
```

Disable the page first and rebuild. Remove the PostgreSQL database and
`/var/lib/homebox` separately when the inventory is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Grocy and Home Assistant integration is not configured
  automatically.
