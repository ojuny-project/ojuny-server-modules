# Attic binary cache

`attic` is a service module for `ojuny-modular-server`. It runs the Attic
content-addressed Nix binary cache server with JWT token authentication and
local or S3 chunk storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `postgresql`
- `garage`, `rustfs`, or `seaweedfs` (S3 storage)
- `monitoring`

Set `storage_type = "s3"` and configure `s3_bucket`, `s3_region` and optionally
`s3_endpoint` to use an S3-compatible store. Put `AWS_ACCESS_KEY_ID` and
`AWS_SECRET_ACCESS_KEY` in the environment file when the store requires
credentials.

## Install and enable

```console
server-modules install ojuny-server-modules:attic
```

Enable the page and rebuild. Use `atticd-atticadm` (provided by the NixOS
module) to create cache tokens.

## Ports and DNS

- Port: `8086`.
- Internal name: `attic.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Local SQLite database and local chunks: `/var/lib/atticd`.
- Generated token secret and optional S3 credentials:
  `/var/lib/ojuny/attic/attic.env`.
- Set `database_url` to a PostgreSQL URL to use the shared database.

## Secrets

`generate_secret = true` creates
`ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64` in the environment file when it is
missing. No token signing key is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:attic
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Custom local storage paths outside `/var/lib/atticd` must be writable by the
  dynamic Attic service user.
