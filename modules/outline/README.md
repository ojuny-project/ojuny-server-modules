# Outline

`outline` is a service module for `ojuny-modular-server`. It runs Outline as a
team wiki and knowledge base with local or S3-compatible upload storage and
optional OIDC login.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

The dependency pages are installed automatically. Outline defaults to a local
PostgreSQL database and local Redis server; set `databaseUrl` and `redisUrl` to
connect to shared instances. The optional `garage`, `rustfs` or `seaweedfs`
modules provide S3-compatible upload storage, and `keycloak` or `authelia` can
provide OIDC login.

## Install and enable

```console
server-modules install ojuny-server-modules:outline
```

Enable the module on the installed page and rebuild. Create the first
administrator account in the web UI.

## Ports and DNS

- HTTP port: `3005`.
- Internal name: `outline.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health path: `/`.

## Data

- PostgreSQL database: `outline` when `databaseUrl = "local"`.
- Local uploads: `<dataDir>`, defaulting to `/var/lib/outline/data`, when
  `storageType = "local"`.
- Application secret key and utility secret: `/var/lib/outline/secret_key` and
  `/var/lib/outline/utils_secret`.

## Secrets

Outline generates its application secret and utility secret on first start in
`/var/lib/outline`. The S3 secret key and OIDC client secret are read from
files outside the flake. No secret is stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:outline
```

Disable the page first and rebuild. Remove the database and upload storage
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- OIDC requires explicit authorization, token and userinfo endpoints from your
  identity provider.
