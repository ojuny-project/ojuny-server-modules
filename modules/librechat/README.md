# LibreChat

`librechat` is a service module for `ojuny-modular-server`. It runs LibreChat as
a multi-provider chat UI for local and remote LLM APIs.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mongodb`
- `meilisearch`

The dependency pages are installed automatically. LibreChat stores conversations
in the shared MongoDB instance and uses the shared Meilisearch service for
search.

## Install and enable

```console
server-modules install ojuny-server-modules:librechat
```

Enable MongoDB, Meilisearch, and LibreChat on their pages and rebuild.

## Ports and DNS

- Port: `3080`.
- Internal name: `librechat.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Application data, uploads, and logs: `/var/lib/ojuny/librechat`.
- Generated secret files: `/var/lib/ojuny/librechat/secrets`.
- MongoDB database: `librechat`.

## Secrets

`ojuny-librechat-secrets.service` generates `CREDS_KEY`, `CREDS_IV`,
`JWT_SECRET`, and `JWT_REFRESH_SECRET` as separate files. They are loaded as
systemd credentials and never stored in the flake. Configure model provider API
keys in LibreChat or a custom environment file.

## Remove

```console
server-modules remove ojuny-server-modules:librechat
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Meilisearch integration requires `services.meilisearch.masterKeyFile` to be
  set by the shared Meilisearch module.
