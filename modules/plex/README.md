# Plex

`plex` is a service module for `ojuny-modular-server`. It runs Plex Media
Server from nixpkgs and keeps the usual direct client ports available.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `media-stack`
- `tdarr`

The Plex service account joins the shared `media` group so library directories
created by the media stack are readable.

## Install and enable

```console
server-modules install ojuny-server-modules:plex
```

Enable the module on the installed page and rebuild. Plex is unfree, so the
server configuration must allow unfree packages.

## Ports and DNS

- Primary port: `32400`.
- Internal name: `plex.<server-hostname>.<domain>`.
- Exposure: `direct` by default, with Plex client ports opened when
  `open_firewall` is enabled, or `proxy` through Caddy.
- Hardware transcoding devices default to `[ "*" ]`.

## Data

- Plex data directory: `/var/lib/ojuny/plex`.
- Media libraries are configured in Plex and can point at media-stack paths.

## Secrets

Plex uses Plex account authentication. Optionally point `claim_token_file` at a
systemd environment file containing `PLEX_CLAIM=claim-...` to claim the server.
No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:plex
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Plex requires the unfree package predicate.
