# Nextcloud Talk signaling

`nextcloud-spreed-signaling` is a service module for `ojuny-modular-server`. It
runs the standalone Nextcloud Talk signaling server, registers it with the
existing Nextcloud Talk app and registers the server as a service.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `nextcloud`
- `coturn`

The dependency pages are installed automatically. The optional `redis`
integration is used when the Redis module is present.

## Install and enable

```console
server-modules install ojuny-server-modules:nextcloud-spreed-signaling
```

Enable Nextcloud first, configure the shared TURN server when calls should use
it, then enable this page and rebuild. The Talk app is installed and registered
with the signaling server automatically.

## Ports and DNS

- Signaling port: `8088`.
- Internal name: `talk.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/api/v1/welcome`.

## Data

- State directory and generated server configuration:
  `/var/lib/ojuny/nextcloud-spreed-signaling`.
- Generated secrets: backend secret, session hash key, session block key and
  internal client secret in the state directory.

## Secrets

`ojuny-nextcloud-spreed-secrets.service` generates the backend, session and
internal secrets with mode `0600` when they are missing. Optional TURN API key
and shared secret files are supplied outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:nextcloud-spreed-signaling
```

Disable the page first and rebuild. Remove the signaling server entry from
Nextcloud Talk when it is no longer used.

## Limits

- No backup field.
- No Docker page dependency.
- Media relay requires a coturn server and TURN credentials.
