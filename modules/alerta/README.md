# Alerta

`alerta` is a service module for `ojuny-modular-server`. It runs the Alerta
incident and alert dashboard and API with a PostgreSQL-backed history.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

## Integrations

- `alertmanager`
- `karma`

The module adds an `alerta` database and owner to the shared PostgreSQL
instance and connects over the local socket.

## Install and enable

```console
server-modules install ojuny-server-modules:alerta
```

Enable the page, enable the shared PostgreSQL page, and rebuild.

## Ports and DNS

- Port: `5000`.
- Internal name: `alerta.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Alerta logs: `/var/log/alerta`.
- Alert history: the `alerta` database in the shared PostgreSQL instance.

## Secrets

Alerta uses its own user database. `authentication_required` and
`signup_enabled` control local signup; no password is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:alerta
```

Disable the page first and rebuild. Database cleanup is manual.

## Limits

- No backup field.
- No Docker page dependency.
