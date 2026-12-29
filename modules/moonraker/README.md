# Moonraker

`moonraker` is a service module for `ojuny-modular-server`. It runs the
Moonraker API and websocket layer for the Klipper 3D printer firmware host.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `klipper`

The dependency page is installed automatically. Enable and configure Klipper
before enabling Moonraker.

## Install and enable

```console
server-modules install ojuny-server-modules:moonraker
```

Enable Klipper first, then enable Moonraker on its page and rebuild.

## Ports and DNS

- HTTP and websocket API port: `7125` by default.
- Internal name: `moonraker.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.
- Trusted client CIDRs control which clients may call the API without a login.

## Data

- State directory: `/var/lib/moonraker`.
- Client-writable configuration files: `/var/lib/moonraker/config`.

## Secrets

Moonraker is protected by trusted-client network restrictions and optional API
keys rather than a flake password. Put any update-manager or notification
secrets in Moonraker's client-managed configuration directory, not in the page.

## Remove

```console
server-modules remove ojuny-server-modules:moonraker
```

Disable the page first and rebuild. Remove `/var/lib/moonraker` separately when
the state is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- System control APIs are disabled unless `allow_system_control` is enabled.
- Klipper firmware and printer configuration stay on the Klipper page.
