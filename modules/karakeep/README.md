# Karakeep

`karakeep` is a service module for `ojuny-modular-server`. It runs Karakeep for
bookmark hoarding, full-text search, and web archiving with a headless browser.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`
- `meilisearch`

The dependency pages are installed automatically. Karakeep stores its data in
the shared PostgreSQL instance and connects to the shared Meilisearch service.

## Install and enable

```console
server-modules install ojuny-server-modules:karakeep
```

Enable PostgreSQL, Meilisearch, and Karakeep on their pages and rebuild.

## Ports and DNS

- Web port: `3001`.
- Browser debugging port: `9222` on loopback.
- Internal name: `karakeep.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Application state and uploads: `/var/lib/karakeep`.
- PostgreSQL database: `karakeep`.
- Headless browser profile: `/var/lib/karakeep-browser`.

## Secrets

Karakeep's init service generates `MEILI_MASTER_KEY` and `NEXTAUTH_SECRET` in
`/var/lib/karakeep/settings.env`. The shared PostgreSQL connection uses the
local Unix socket without a password.

## Remove

```console
server-modules remove ojuny-server-modules:karakeep
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The shared Meilisearch master key file is copied into the Karakeep settings
  file; when the shared instance disables its master key, Karakeep generates
  and uses its own key.
