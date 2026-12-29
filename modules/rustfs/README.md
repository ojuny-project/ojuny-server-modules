# RustFS

`rustfs` is a service module for `ojuny-modular-server`. It runs RustFS, an
S3-compatible object storage server with a built-in web console.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `immich`
- `ente`
- `outline`
- `paperless`
- `attic`
- `backrest`
- `nextcloud`
- `garage` and `seaweedfs` as alternative S3-compatible stores.

## Install and enable

```console
server-modules install ojuny-server-modules:rustfs
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- S3 API port: `9000`, registered as a local service.
- Console port: `9001`.
- Console internal name: `s3.<server-hostname>.<domain>`.
- Console exposure: `proxy` by default or `local`.

## Data

- Object storage data: `/var/lib/ojuny/rustfs`.
- Region defaults to `us-east-1`.

## Secrets

`ojuny-rustfs-secrets.service` generates `RUSTFS_ACCESS_KEY` and
`RUSTFS_SECRET_KEY` in `/var/lib/ojuny/rustfs/credentials.env` when the file is
missing. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:rustfs
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Credential generation is enabled by default; disable it when supplying an
  externally managed credentials file.
