# Jackett

`jackett` is a service module for `ojuny-modular-server`. It runs Jackett as a
Torznab and indexer proxy for media automation services.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `flaresolverr`, `media-stack`, and
`readarr`.

## Install and enable

```console
server-modules install ojuny-server-modules:jackett
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `9117`.
- Internal name: `jackett.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Configuration and indexer data: `/var/lib/ojuny/jackett`.

## Secrets

No secret is stored in the page or metadata. Add indexer credentials through
the Jackett web interface.

## Remove

```console
server-modules remove ojuny-server-modules:jackett
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- FlareSolverr and indexer credentials are configured through the Jackett web
  interface.
