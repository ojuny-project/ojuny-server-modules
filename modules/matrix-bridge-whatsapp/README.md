# Matrix WhatsApp bridge

`matrix-bridge-whatsapp` is a service module for `ojuny-modular-server`. It runs
the mautrix-whatsapp appservice bridge between Matrix and WhatsApp and registers
its appservice with Synapse.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `matrix-synapse`

The dependency page is installed automatically. Enable Synapse and then enable
this bridge; the bridge adds its registration file to Synapse automatically.

## Install and enable

```console
server-modules install ojuny-server-modules:matrix-bridge-whatsapp
```

Enable Synapse first, then enable this module on its page and rebuild.

## Ports and DNS

- Internal appservice port: `29318` on the local host.
- Exposure: `local`. Synapse reaches the bridge directly; no public web UI is
  registered.
- Set `homeserver_address` and `homeserver_domain` to match Synapse.

## Data

- Bridge state: `/var/lib/mautrix-whatsapp`.
- Generated registration file:
  `/var/lib/mautrix-whatsapp/whatsapp-registration.yaml`.

## Secrets

The NixOS bridge module generates the appservice tokens and registration file.
Encryption pickle keys and provisioning secrets belong in an environment file
referenced by `environment_file`; they are not stored in the page.

## Remove

```console
server-modules remove ojuny-server-modules:matrix-bridge-whatsapp
```

Disable the page first and rebuild. Remove `/var/lib/mautrix-whatsapp`
separately when the bridge data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- WhatsApp pairing happens through the bridge management room.
- The appservice port is fixed by the upstream bridge defaults.
