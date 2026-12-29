# Uptime Kuma

`uptime-kuma` is a service module for `ojuny-modular-server`. It runs the
Uptime Kuma uptime monitor and status page.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

The module can notify `ntfy-sh` or `gotify` through Uptime Kuma notification
settings. Configure the notification provider in the web UI.

## Install and enable

```console
server-modules install ojuny-server-modules:uptime-kuma
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `3001`.
- Internal name: `uptime-kuma.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

Uptime Kuma stores its SQLite database in `/var/lib/uptime-kuma`, owned by the
dynamic service user through the `StateDirectory`.

## Secrets

Uptime Kuma stores account passwords and notification credentials in its own
database. No secret is stored in the page, metadata or Nix store. Optional
environment variables can be supplied through the `settings` factory option.

## Remove

```console
server-modules remove ojuny-server-modules:uptime-kuma
```

Disable the page first and rebuild. Remove `/var/lib/uptime-kuma` separately
when the monitor data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- ICMP ping monitors need the service user to have ping capabilities, which
  the NixOS module grants through its bundled ping helper.
