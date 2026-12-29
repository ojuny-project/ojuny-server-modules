# Factorio

`factorio` is a service module for `ojuny-modular-server`. It runs a dedicated
headless Factorio server with a direct game port.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:factorio
```

Enable the module on the installed page and rebuild. The `factorio-headless`
package is unfree; allow it in the Nix configuration when required.

## Ports and DNS

- Game port: `34197/udp`.
- Exposure: `direct`; forward or open the game port on the LAN interface.

## Data

Saves and server state live in the `services.factorio` state directory under
`/var/lib/factorio`.

## Secrets

Use `extra_settings_file` with a JSON file outside the flake for
`game-password`, `token` or login credentials. Do not put secrets in the page
or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:factorio
```

Disable the page first and rebuild. Remove `/var/lib/factorio` separately when
the saves are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Mods are not managed by this module.
