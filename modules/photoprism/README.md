# PhotoPrism

`photoprism` is a service module for `ojuny-modular-server`. It runs the
PhotoPrism photo management server with local originals, import and storage
directories.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `mariadb` when the `database` option is set to `mariadb`.
- Any of `garage`, `rustfs` or `seaweedfs` for S3-compatible storage.

## Install and enable

```console
server-modules install ojuny-server-modules:photoprism
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `2342`.
- Internal name: `photos.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- Originals: `/var/lib/ojuny/photos/originals`.
- Import directory: `/var/lib/ojuny/photos/import`.
- Storage and cache: `/var/lib/ojuny/photos/storage`.
- SQLite or MariaDB database selected by the `database` option.

## Secrets

`ojuny-photoprism-secrets.service` generates the administrator password and,
when MariaDB is selected, the database password. Both are stored under
`/var/lib/ojuny/photos` and are never stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:photoprism
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- MariaDB integration requires the `mariadb` module to be enabled.
