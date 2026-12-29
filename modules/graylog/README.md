# Graylog

`graylog` is a service module for `ojuny-modular-server`. It runs a Graylog
server for centralized log collection, search and analysis.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `mongodb`
- `opensearch`

The dependency pages are installed automatically. Point `mongodbUri` and
`opensearchUrls` at the shared instances.

## Install and enable

```console
server-modules install ojuny-server-modules:graylog
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `9000`.
- Internal name: `graylog.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/api/system/health`.

## Data

- `/var/lib/ojuny/graylog`: configuration, secrets, journal, plugins and node
  data.
- MongoDB database: `graylog`.
- OpenSearch indices managed by Graylog.

## Secrets

`ojuny-graylog-config.service` generates the Graylog password secret and root
password on first start in `/var/lib/ojuny/graylog`, and writes the root
password hash to the configuration. Print the generated root password as root
with:

```console
ojuny-graylog-password
```

No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:graylog
```

Disable the page first and rebuild. Remove the data directory, MongoDB database
and OpenSearch indices separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional logging integration is not configured automatically.
