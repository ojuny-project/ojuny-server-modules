# Kavita

`kavita` is a service module for `ojuny-modular-server`. It runs Kavita as a
reading server for comics, manga, and ebooks.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Optional integrations include `readarr` and `media-stack`.

## Install and enable

```console
server-modules install ojuny-server-modules:kavita
```

Enable the module on the installed page and rebuild. Add library folders
through the Kavita web interface.

## Ports and DNS

- Port: `5000`.
- Internal name: `kavita.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- State and configuration: `/var/lib/ojuny/kavita`.
- Token signing key: `/var/lib/ojuny/kavita/token-key`.

## Secrets

`ojuny-kavita-secrets.service` generates the token signing key when it is
missing. The key is loaded as a systemd credential and never stored in the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:kavita
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Libraries are managed through the Kavita web interface.
