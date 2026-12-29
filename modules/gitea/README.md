# Gitea

`gitea` is a service module for `ojuny-modular-server`. It runs Gitea Git
hosting and collaboration on PostgreSQL.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Gitea provisions its database
and role on the local PostgreSQL server.

## Integration

- `gitea-actions-runner`: optional Actions runner.
- `woodpecker-server`: optional CI server.
- `authelia`, `keycloak`: optional SSO providers.

## Install and enable

```console
server-modules install ojuny-server-modules:gitea
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3003`.
- Internal name: `gitea.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Built-in SSH port: `2223` (open it separately when remote Git SSH access is
  needed).

## Data

- Gitea state, repositories and LFS data: `/var/lib/ojuny/gitea`.
- PostgreSQL database: `gitea`, owned by role `gitea`.

## Secrets

Gitea generates its internal secrets under the state directory. PostgreSQL uses
local socket peer authentication. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:gitea
```

Disable the page first and rebuild. Remove the state directory and database
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The built-in SSH port is not added to the service firewall automatically.
