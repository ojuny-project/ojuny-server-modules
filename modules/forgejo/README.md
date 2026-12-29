# Forgejo

`forgejo` is a service module for `ojuny-modular-server`. It runs a lightweight
Forgejo Git forge with repositories, packages, registries and Actions support.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Forgejo provisions its database
and role on the local PostgreSQL server.

## Integration

- `forgejo-runner`: optional Actions runner.
- `woodpecker-server`: optional CI server.
- `authelia`, `keycloak`: optional SSO providers.

## Install and enable

```console
server-modules install ojuny-server-modules:forgejo
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3001`.
- Internal name: `forgejo.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Built-in SSH port: `2222` (open it separately when remote Git SSH access is
  needed).

## Data

- Forgejo state, repositories and LFS data: `/var/lib/ojuny/forgejo`.
- PostgreSQL database: `forgejo`, owned by role `forgejo`.

## Secrets

Forgejo generates its internal secret and OAuth JWT keys under the state
directory. PostgreSQL uses local socket peer authentication. No secret is stored
in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:forgejo
```

Disable the page first and rebuild. Remove the state directory and database
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The built-in SSH port is not added to the service firewall automatically.
