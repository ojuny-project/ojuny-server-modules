# Hydra

`hydra` is a service module for `ojuny-modular-server`. It runs the Hydra build
server, the builder and declarative jobsets, and registers the web interface in
the service registry.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:hydra
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3000`.
- Internal name: `hydra.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Hydra database: the `services.hydra` PostgreSQL database.
- Generated jobsets file: a store path built from the page jobset table.
- The default jobset builds `github:ojuny-project/ojuny-template`.

## Secrets

The administrator password hash is set with `adminPasswordHash`. The default
`!` locks the administrator until a hash is supplied. No plain password is
stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:hydra
```

Disable the page first and rebuild. The Hydra database is removed with the
service.

## Limits

- No backup field.
- No Docker page dependency.
- The module does not manage a binary cache. The base cache module is separate.
