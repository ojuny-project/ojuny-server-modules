# Typesense

`typesense` is a service module for `ojuny-modular-server`. It runs Typesense
as the shared full-text search backend.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

The module can be paired with `meilisearch` or `qdrant` as alternative search
backends. No automatic wiring is required; point clients at the Typesense API.

## Install and enable

```console
server-modules install ojuny-server-modules:typesense
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- API port: `8108`.
- Internal name: `typesense.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

Typesense stores its index data in `/var/lib/typesense`, owned by the
`typesense` system user.

## Secrets

`ojuny-typesense-secrets.service` generates a random admin API key in
`/var/lib/ojuny/typesense/api-key` when the file is empty. Point `apiKeyFile`
at an existing file and disable `generateApiKey` to manage the key externally.
The key is never stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:typesense
```

Disable the page first and rebuild. Remove `/var/lib/typesense` separately when
the search index is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- One Typesense node per enabled module instance.
