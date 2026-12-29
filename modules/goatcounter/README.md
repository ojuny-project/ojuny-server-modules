# GoatCounter

`goatcounter` is a service module for `ojuny-modular-server`. It runs the
minimal privacy-friendly GoatCounter web analytics server with embedded SQLite
storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:goatcounter
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8093`.
- Internal name: `goatcounter.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- `/var/lib/goatcounter`: GoatCounter database and runtime state.

## Secrets

No secret is stored in the flake. Configure site settings and administrator
access through the application after the first start.

## Remove

```console
server-modules remove ojuny-server-modules:goatcounter
```

Disable the page first and rebuild. Remove `/var/lib/goatcounter` separately
when it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Umami and Plausible integration is not configured automatically.
