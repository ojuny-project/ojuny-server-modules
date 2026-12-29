# Paperless-ngx

`paperless` is a service module for `ojuny-modular-server`. It runs
Paperless-ngx for document ingestion, OCR, indexing and search.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `redis`

Dependency pages are installed automatically. Paperless stores its database in
the shared PostgreSQL host and its task queue in the shared Redis host.

## Integrations

- `gotenberg` for Office document conversion.
- `tika` for text extraction.
- Any of `garage`, `rustfs` or `seaweedfs` for S3-compatible storage.

When Gotenberg or Tika are enabled, Paperless is pointed at their local ports.

## Install and enable

```console
server-modules install ojuny-server-modules:paperless
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Loopback port: `28981`.
- Internal name: `paperless.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- Data directory: `/var/lib/ojuny/paperless`.
- Media directory: `/var/lib/ojuny/paperless/media`.
- Consumption directory: `/var/lib/ojuny/paperless/consume`.
- PostgreSQL database: `paperless`.

## Secrets

`ojuny-paperless-secrets.service` generates the superuser password without a
default in the flake and writes it to `/var/lib/ojuny/paperless/admin-password`.
No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:paperless
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The module requires local PostgreSQL and Redis pages.
