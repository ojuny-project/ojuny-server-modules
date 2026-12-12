# Pi-hole

`pihole` is a service module for `ojuny-modular-server`. It runs Pi-hole as an
internal ad-blocking DNS service in its own container. The base DNS server keeps
port 53 and forwards to Pi-hole when the module is configured to do so.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:pihole
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Internal DNS port: `5335` on loopback.
- Web UI port: `8081`.
- Internal name: `pihole.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

The module never claims port 53.

## Data

- `/var/lib/ojuny/pihole/etc-pihole`
- `/var/lib/ojuny/pihole/etc-dnsmasq.d`
- Password environment file: `/var/lib/ojuny/pihole/pihole.env`

## Secrets

The web password is written to `passwordFile` by
`pihole-secrets.service`. Print it with `ojuny-pihole-password` and rotate it
with `ojuny-pihole-rotate-password`. Disable `generatePassword` when the file is
supplied from outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:pihole
```

Disable the page first and rebuild. Remove the state directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The base DNS forwarder must be pointed at `dnsPort` separately.
