# Minecraft server

`minecraft-server` is a service module for `ojuny-modular-server`. It runs a
dedicated Minecraft Java Edition server with a direct game port.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:minecraft-server
```

Read the Minecraft EULA, set `eula = true` on the installed page, enable the
module and rebuild.

## Ports and DNS

- Game TCP port: `25565` by default.
- Exposure: `direct`. The module does not publish an HTTP hostname or proxy
  virtual host.
- Open the game port in the network firewall separately when remote clients
  connect.

## Data

- Server directory: `/var/lib/minecraft`.
- World data, server properties and plugin files stay in the server directory.

## Secrets

The server runs in online mode by default and authenticates players through
Mojang. RCON is disabled. Do not store operator passwords in the page; use the
server console or files in the server directory.

## Remove

```console
server-modules remove ojuny-server-modules:minecraft-server
```

Disable the page first and rebuild. Remove `/var/lib/minecraft` separately when
the world data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The EULA is not accepted by default; enabling without `eula = true` fails the
  assertion.
- Mod and plugin installation stays manual inside the server directory.
