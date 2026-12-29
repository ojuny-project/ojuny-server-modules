# Authentik

`authentik` is a service module for `ojuny-modular-server`. It runs the
Authentik identity provider as official server and worker containers with a
shared PostgreSQL database and Redis cache.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

## Integrations

- `nextcloud`
- `forgejo`
- `gitea`
- `keycloak`

## Install and enable

```console
server-modules install ojuny-server-modules:authentik
```

Enable the page, enable PostgreSQL and Redis, and rebuild. Complete the initial
setup in the web UI.

## Ports and DNS

- Port: `9000`.
- Internal name: `authentik.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Uploaded media and files: `/var/lib/ojuny/authentik/data`.
- Secrets and generated database password: `/var/lib/ojuny/authentik`.

## Secrets

`ojuny-authentik-secrets.service` generates the Authentik secret key and the
PostgreSQL role password. `ojuny-authentik-db.service` applies the role
password to the `authentik` database role. Containers read both secrets through
mounted files.

## Remove

```console
server-modules remove ojuny-server-modules:authentik
```

Disable the page first and rebuild. Database and volume cleanup is manual.

## Limits

- No backup field.
- No Docker page dependency; the module declares its own OCI containers.
- The official image is pinned by default; override `image` to upgrade.
