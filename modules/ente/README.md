# Ente

`ente` is a service module for `ojuny-modular-server`. It runs the Ente
Museum API server and Ente web app in OCI containers against the shared
PostgreSQL database and an S3-compatible object store.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The PostgreSQL dependency page is installed automatically. Ente requires the
shared PostgreSQL service to be enabled and integrates with SeaweedFS, Garage
or RustFS for S3-compatible photo storage.

## Install and enable

```console
server-modules install ojuny-server-modules:ente
```

Enable PostgreSQL and one of the S3 providers, create the configured S3
credential files and bucket, then enable the module on its page and rebuild.

## Ports and DNS

- Web app: `3000` on loopback, internal name
  `ente.<server-hostname>.<domain>`.
- Museum API: `8080`, internal name `ente-api.<server-hostname>.<domain>`.
- Exposure: both services use `proxy` through Caddy.

## Data

- Generated configuration and secret environment file:
  `/var/lib/ojuny/ente`.
- PostgreSQL database: `ente`.
- Photos and metadata are stored in the selected S3-compatible bucket.

## Secrets

Create `s3AccessKeyFile` and `s3SecretKeyFile` containing the object storage
credentials; they are read at startup and never enter the flake.
`ojuny-ente-secrets.service` generates the database password, JWT secret and
encryption keys, writes `museum.yaml` and synchronizes the PostgreSQL role
password through `ojuny-ente-db.service`.

## Remove

```console
server-modules remove ojuny-server-modules:ente
```

Disable the page first and rebuild. Database and object storage data remain on
disk.

## Limits

- No backup field.
- No Docker page dependency; the module declares its own OCI containers.
- The Museum container uses host networking to reach loopback PostgreSQL.
- Only the Photos web app is proxied; albums and other Ente web apps are not
  exposed by this module.
