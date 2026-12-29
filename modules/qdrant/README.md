# Qdrant

`qdrant` is a service module for `ojuny-modular-server`. It runs the Qdrant
vector search database with HTTP and gRPC APIs.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `ollama`
- `open-webui`
- `local-ai`

## Install and enable

```console
server-modules install ojuny-server-modules:qdrant
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP API and dashboard port: `6333`.
- gRPC API port: `6334`.
- Exposure: `local` by default, or `proxy` through Caddy.
- Internal name when proxied: `qdrant.<server-hostname>.<domain>`.

## Data

- Storage and snapshots: `/var/lib/ojuny/qdrant`.
- The service runs as the dedicated `qdrant` system user.

## Secrets

Qdrant listens on loopback without API key authentication by default. Keep it
local or protect the proxied endpoint at the network layer.

## Remove

```console
server-modules remove ojuny-server-modules:qdrant
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- No built-in API key option is exposed in this module.
