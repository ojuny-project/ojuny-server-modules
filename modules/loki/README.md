# Loki

`loki` is a service module for `ojuny-modular-server`. It runs Grafana Loki as
a log aggregation store for the local monitoring stack.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `alloy`, `monitoring`, and an S3-compatible
object store from the `garage`, `rustfs`, and `seaweedfs` modules.

## Install and enable

```console
server-modules install ojuny-server-modules:loki
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `3100`.
- Internal gRPC port: `9096` on loopback.
- Internal name: `loki.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Chunks, indexes, rules, cache, and compaction state:
  `/var/lib/ojuny/loki`.
- Log data uses filesystem storage with a `720h` retention period by default.

## Secrets

Loki runs with authentication disabled and is restricted to local networks by
the reverse proxy. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:loki
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Log shipping requires a collector configured to push to the Loki HTTP API.
