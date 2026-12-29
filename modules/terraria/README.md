# Terraria

`terraria` is a service module for `ojuny-modular-server`. It runs a dedicated
Terraria server and exposes the game port directly.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

None.

## Install and enable

```console
server-modules install ojuny-server-modules:terraria
```

Enable the module on the installed page and rebuild. The server console is
available through the `terraria` tmux socket under the data directory.

## Ports and DNS

- Game port: `7777` TCP and UDP, exposed directly.
- The game port is opened in the firewall when `openFirewall` is enabled.
- Service registry label: `terraria`.

## Data

- World and configuration directory: `/var/lib/ojuny/terraria`.
- Default world file: `/var/lib/ojuny/terraria/World.wld`.

## Secrets

No password is stored in the page or the metadata. Restrict access with
firewall rules or an external VPN when the server should not be public.

## Remove

```console
server-modules remove ojuny-server-modules:terraria
```

Disable the page first and rebuild. Remove the data directory separately when
the world save is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The `terraria-server` package is unfree; enable unfree packages in the base
  server before enabling this module.
- No server password option is exposed to keep secrets out of the Nix store.
