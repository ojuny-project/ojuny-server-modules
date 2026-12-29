# Passbolt

`passbolt` is a service module for `ojuny-modular-server`. It runs the Passbolt
CE container with GPG and JWT key material stored on the host.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mariadb`

The dependency page is installed automatically. `ojuny-passbolt-db.service`
creates the Passbolt database and user on the shared MariaDB host.

## Integrations

- `vaultwarden`
- `bitwarden-official`

## Install and enable

```console
server-modules install ojuny-server-modules:passbolt
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `8083`, mapped to container port `80`.
- Internal name: `passbolt.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- `/var/lib/ojuny/passbolt/gpg`: GPG key material.
- `/var/lib/ojuny/passbolt/jwt`: JWT signing keys.

## Secrets

`ojuny-passbolt-secrets.service` generates `DATASOURCE_DEFAULT_PASSWORD` in
`/var/lib/ojuny/passbolt/database.env`. The file is mounted into the container as
an environment file and is never stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:passbolt
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The container reaches MariaDB through `host.docker.internal`.
