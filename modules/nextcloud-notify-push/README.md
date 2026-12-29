# Nextcloud notify_push

`nextcloud-notify-push` is a service module for `ojuny-modular-server`. It runs
the Nextcloud notify_push daemon behind the existing Nextcloud virtual host at
`/push/` and configures the notify_push app through the packaged NixOS module.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `nextcloud`

The dependency page is installed automatically. The optional `redis`
integration is used by Nextcloud and notify_push when the Redis module is
present.

## Install and enable

```console
server-modules install ojuny-server-modules:nextcloud-notify-push
```

Enable Nextcloud first, then enable this page and rebuild. The notify_push app
is installed and configured automatically.

## Ports and DNS

notify_push listens on a Unix socket and is proxied through Nextcloud at
`/push/`. It has no separate port or host name.

## Data

notify_push uses its own table prefix in the Nextcloud database. No separate
state path is created.

## Secrets

The shared database credentials are read from the Nextcloud configuration. No
secret is stored in the page or the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:nextcloud-notify-push
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Requires Nextcloud on PostgreSQL or MariaDB, not SQLite.
