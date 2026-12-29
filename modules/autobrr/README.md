# Autobrr

`autobrr` is a service module for `ojuny-modular-server`. It runs autobrr to
watch announce feeds and trigger downloads in existing torrent clients.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`
- `media-downloads`

## Install and enable

```console
server-modules install ojuny-server-modules:autobrr
```

Enable the page and rebuild. Add indexers and download clients in the autobrr
web UI.

## Ports and DNS

- Port: `7474`.
- Internal name: `autobrr.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

Autobrr uses the NixOS `services.autobrr` state directory under `/var/lib/autobrr`.

## Secrets

Autobrr has its own local login and stores client credentials in its data
directory. No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:autobrr
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
