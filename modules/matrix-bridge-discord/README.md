# Matrix Discord bridge

`matrix-bridge-discord` is a service module for `ojuny-modular-server`. It runs
the mautrix-discord appservice bridge between Matrix and Discord and registers
its appservice with Synapse.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `matrix-synapse`

The dependency page is installed automatically. Enable Synapse and then enable
this bridge; the bridge adds its registration file to Synapse automatically.

## Install and enable

```console
server-modules install ojuny-server-modules:matrix-bridge-discord
```

Enable Synapse first, then enable this module on its page and rebuild.

## Ports and DNS

- Internal appservice port: `29334` on the local host.
- Exposure: `local`. Synapse reaches the bridge directly; no public web UI is
  registered.
- Set `homeserver_address` and `homeserver_domain` to match Synapse.

## Data

- Bridge state: `/var/lib/mautrix-discord`.
- Generated registration file: `/var/lib/mautrix-discord/discord-registration.yaml`.

## Secrets

The NixOS bridge module generates the appservice tokens and registration file.
Additional bridge secrets belong in an environment file referenced by
`environment_file`; they are not stored in the page.

## Remove

```console
server-modules remove ojuny-server-modules:matrix-bridge-discord
```

Disable the page first and rebuild. Remove `/var/lib/mautrix-discord`
separately when the bridge data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Discord authentication and room mapping happen in the bridge management room.
- The appservice port is fixed by the upstream bridge defaults.
