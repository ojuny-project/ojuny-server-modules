# OpenSearch

`opensearch` is a service module for `ojuny-modular-server`. It runs OpenSearch
as a single-node search and log index for analytics and logging services.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `opensearch-dashboards`, `graylog` and `logging` modules can
use the OpenSearch HTTP API.

## Install and enable

```console
server-modules install ojuny-server-modules:opensearch
```

Enable the module on the installed page and rebuild. The module uses a
single-node cluster by default.

## Ports and DNS

- HTTP port: `9200`.
- Transport port: `9300`.
- Exposure: `local` by default on loopback, `direct` on all interfaces, or
  `proxy` through the reverse proxy using `hostName` and optional `publicHost`.
- Health path: `/_cluster/health`.

## Data

- Index data, configuration and logs: the default `/var/lib/opensearch` data
  directory.

## Secrets

The security plugin is disabled by default for local single-node use, so no
credentials are stored in the flake. Enable the plugin and configure TLS
certificates through the base OpenSearch options before exposing the API to
untrusted networks.

## Remove

```console
server-modules remove ojuny-server-modules:opensearch
```

Disable the page first and rebuild. Remove `/var/lib/opensearch` separately when
the index is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module configures a single-node cluster; multi-node clustering and plugin
  installation stay in the base NixOS OpenSearch options.
