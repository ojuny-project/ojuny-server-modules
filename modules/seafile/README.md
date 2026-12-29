# Seafile

`seafile` is a service module for `ojuny-modular-server`. It runs the Seafile
Community server in an OCI container and connects it to the shared MariaDB and
memcached services.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mariadb`
- `memcached`

The dependency pages are installed automatically. The MariaDB server must be
reachable from the container through `databaseHost`, and memcached must be
reachable on `memcachedPort`.

## Integration

- `syncthing` and `resilio-sync` are alternative file synchronization services.

## Install and enable

```console
server-modules install ojuny-server-modules:seafile
```

Enable the module on the installed page and rebuild. On first start the module
creates the `ccnet_db`, `seafile_db` and `seahub_db` databases, creates the
`seafile` database user and initializes the administrator account.

## Ports and DNS

- Web port: `8000` on loopback when proxied.
- Internal name: `seafile.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Database port: `3306`; memcached port: `11211`.

## Data

- Shared data directory: `/var/lib/ojuny/seafile`, mounted at `/shared` in the
  container.
- Secret environment file: `/var/lib/ojuny/seafile/seafile.env`.

## Secrets

`ojuny-seafile-secrets.service` generates the database password, database root
password, administrator password and JWT key in the secret environment file
when they are missing. The page and metadata contain no secret. Disable
`generateSecrets` when the file is supplied outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:seafile
```

Disable the page first and rebuild. Remove the data directory and the generated
databases separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module uses the shared MariaDB and memcached dependency pages.
- Only one Seafile server instance is supported per host.
