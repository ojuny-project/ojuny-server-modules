# BookStack

`bookstack` is a service module for `ojuny-modular-server`. It runs the PHP
BookStack wiki with books, chapters and page permissions on MariaDB.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mariadb`

## Integrations

- `nextcloud`
- `outline`
- `wiki-js`

## Install and enable

```console
server-modules install ojuny-server-modules:bookstack
```

Enable the page, enable the shared MariaDB page, and rebuild. Create the first
administrator account in the BookStack web UI.

## Ports and DNS

- Port: `8082`.
- Internal name: `bookstack.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Uploads, cache and storage: `/var/lib/bookstack` by default.
- Generated application key: `/var/lib/ojuny/bookstack/app_key`.
- Database: `bookstack` in the shared MariaDB instance.

## Secrets

`ojuny-bookstack-secrets.service` generates the Laravel application key. The
database connection uses local socket authentication; no database password is
stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:bookstack
```

Disable the page first and rebuild. Database cleanup is manual.

## Limits

- No backup field.
- No Docker page dependency.
- Uses a local nginx virtual host and php-fpm for the PHP application.
