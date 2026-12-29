# OpenSearch Dashboards

`opensearch-dashboards` is a service module for `ojuny-modular-server`. It runs
OpenSearch Dashboards as the browser UI for the local OpenSearch service.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `opensearch`

The dependency page is installed automatically. The optional `graylog`
integration can share the same OpenSearch backend for log exploration.

## Install and enable

```console
server-modules install ojuny-server-modules:opensearch-dashboards
```

Enable OpenSearch first, then enable this page and rebuild.

## Ports and DNS

- HTTP port: `5601`.
- Internal name: `dashboards.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/api/status`.

## Data

- Dashboards saved objects and state: the default
  `/var/lib/opensearch-dashboards` state directory.

## Secrets

The Dashboards security plugin is disabled by default to match the local
OpenSearch module. No secret is stored in the page or the metadata. Enable the
security plugin and configure credentials through the base NixOS options before
exposing both services to untrusted networks.

## Remove

```console
server-modules remove ojuny-server-modules:opensearch-dashboards
```

Disable the page first and rebuild. Remove
`/var/lib/opensearch-dashboards` separately when it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Requires the `opensearch` module on the same host by default.
