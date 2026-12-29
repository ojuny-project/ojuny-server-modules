# Readarr

`readarr` is a service module for `ojuny-modular-server`. It runs Readarr for
book acquisition and library automation.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`
- `media-downloads`
- `kavita`
- `komga`
- `calibre-web`

## Install and enable

```console
server-modules install ojuny-server-modules:readarr
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `8787`.
- Internal name: `readarr.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Configuration and database: `/var/lib/ojuny/media-config/readarr`.
- The service user joins the shared `media` group for library access.

## Secrets

Readarr generates its API key in its configuration directory. Download client
and indexer credentials stay in the Readarr web UI configuration.

## Remove

```console
server-modules remove ojuny-server-modules:readarr
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Local access disables authentication; keep the proxy restricted to local
  networks.
