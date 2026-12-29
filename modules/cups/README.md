# CUPS

`cups` is a service module for `ojuny-modular-server`. It runs the CUPS print
server with printer sharing and the standard CUPS web interface.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. When `avahi` is enabled, CUPS shares discovered printers over mDNS.
Scanservjs can run alongside it for network scanning.

## Install and enable

```console
server-modules install ojuny-server-modules:cups
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- IPP and web port: `631`.
- Internal name: `cups.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy for the web interface, or `direct` to serve
  IPP and the web interface on the LAN interface.

## Data

- CUPS configuration: `/var/lib/cups`.
- Spooled jobs: `/var/spool/cups`.
- Cache: `/var/cache/cups`.

## Secrets

CUPS administration uses system PAM accounts through the `cups` PAM service.
No secret is stored in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:cups
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Gutenprint drivers are always included; HPLIP is optional.
