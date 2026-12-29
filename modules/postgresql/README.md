# PostgreSQL

`postgresql` is a service module for `ojuny-modular-server`. It runs the shared
PostgreSQL database host used by dependent modules.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `immich`
- `paperless`
- `outline`
- `keycloak`
- `headscale`
- `plausible`
- `firefly-iii`

Dependent modules append their databases to `ojuny.postgresql.databases`. Each
database gets a same-name owner role.

## Install and enable

```console
server-modules install ojuny-server-modules:postgresql
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- PostgreSQL port: `5432`.
- Listens on `127.0.0.1` by default.
- Registered as a local TCP service, not as a proxied web service.

## Data

PostgreSQL stores its data in the default `services.postgresql` state
directory, `/var/lib/postgresql`.

## Secrets

Local roles use socket authentication. No password is stored in the flake.
When `listen_addresses` allows remote connections, configure authentication
outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:postgresql
```

Disable the page first and rebuild. Remove modules that depend on it first.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not manage remote PostgreSQL servers.
