# Memos

`memos` is a service module for `ojuny-modular-server`. It runs the lightweight
Memos note-taking server with local storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:memos
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `5230` by default.
- Internal name: `memos.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.

## Data

- Data directory: `/var/lib/memos` by default.
- The embedded SQLite database and uploaded files live in the data directory.

## Secrets

No secret is stored in the page. The first account is created in the Memos web
UI. Add extra environment variables through `services.memos.settings` and keep
secret values in an external file.

## Remove

```console
server-modules remove ojuny-server-modules:memos
```

Disable the page first and rebuild. Remove the data directory separately when
the notes are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Memos uses embedded SQLite; external databases are not configured.
- The instance URL should match the hostname used in the browser.
