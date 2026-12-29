# FlareSolverr

`flaresolverr` is a service module for `ojuny-modular-server`. It runs the
internal browser proxy used by indexer managers to solve Cloudflare challenges.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `jackett`: optional indexer proxy client.
- `media-stack`: optional Prowlarr client.

## Install and enable

```console
server-modules install ojuny-server-modules:flaresolverr
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Internal proxy port: `8191`.
- Exposure: `local` by default, or `proxy` for LAN access through Caddy.

## Data

FlareSolverr is stateless; its browser runtime directory is recreated by its
systemd unit.

## Secrets

No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:flaresolverr
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Point indexer managers at `http://127.0.0.1:8191`.
