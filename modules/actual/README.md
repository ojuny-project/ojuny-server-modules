# Actual Budget

`actual` is a service module for `ojuny-modular-server`. It runs Actual Budget,
a lightweight self-hosted budgeting app whose budget files stay in local
storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `firefly-iii`
- `firefly-iii-data-importer`

The integration metadata is advisory. Importing or migrating data between
Actual and Firefly III is a user workflow; no automatic cross-service wiring is
performed.

## Install and enable

```console
server-modules install ojuny-server-modules:actual
```

Enable the page and rebuild.

## Ports and DNS

- Port: `5006`.
- Internal name: `actual.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, LAN-only, or `direct`.

## Data

- Server state, budget blobs and server metadata: `/var/lib/actual`.

## Secrets

Actual uses local password authentication stored in its own data directory.
No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:actual
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
