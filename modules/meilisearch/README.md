# Meilisearch

`meilisearch` is a service module for `ojuny-modular-server`. It runs the
shared Meilisearch full-text search backend on loopback for other modules.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Other modules such as bookmark and chat services depend on this search
backend.

## Install and enable

```console
server-modules install ojuny-server-modules:meilisearch
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP API port: `7700` on `127.0.0.1` by default.
- Exposure: `local`. Meilisearch is an internal API and is not published by the
  reverse proxy.

## Data

- Index data: `/var/lib/meilisearch`.
- Master key file: `/var/lib/ojuny/meilisearch/master.key` by default.

## Secrets

`ojuny-meilisearch-secrets.service` generates the master key when it is missing.
Disable `generate_master_key` and supply `master_key_file` from outside the
flake for managed secret rotation. The key is passed through a systemd
credential.

## Remove

```console
server-modules remove ojuny-server-modules:meilisearch
```

Disable the page first and rebuild. Remove `/var/lib/meilisearch` and the key
file separately when the index is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- API keys for individual applications are managed in Meilisearch, not in the
  page.
