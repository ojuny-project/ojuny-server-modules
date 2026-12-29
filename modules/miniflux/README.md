# Miniflux

`miniflux` is a service module for `ojuny-modular-server`. It runs the minimal
RSS feed reader backed by the shared PostgreSQL service.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Enable the PostgreSQL page
before enabling Miniflux.

## Install and enable

```console
server-modules install ojuny-server-modules:miniflux
```

Enable the PostgreSQL page, then enable Miniflux on its page and rebuild.

## Ports and DNS

- HTTP port: `8080` by default.
- Internal name: `miniflux.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.

## Data

- PostgreSQL database: `miniflux` owned by role `miniflux`.
- Generated admin credentials: `/var/lib/ojuny/miniflux/admin.env`.

## Secrets

`ojuny-miniflux-secrets.service` generates `ADMIN_USERNAME` and `ADMIN_PASSWORD`
in the admin credentials file when it is missing. Print the password with
`sudo cat /var/lib/ojuny/miniflux/admin.env`. Supply the file externally with
`generate_admin_credentials = false` for managed rotation.

## Remove

```console
server-modules remove ojuny-server-modules:miniflux
```

Disable the page first and rebuild. The database and credentials file remain
until removed separately.

## Limits

- No backup field.
- No Docker page dependency.
- Feed fetching and integrations use Miniflux configuration outside this page.
- The admin credentials file is root-only and not stored in the flake.
