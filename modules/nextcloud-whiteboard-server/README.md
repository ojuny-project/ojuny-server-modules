# Nextcloud Whiteboard

`nextcloud-whiteboard-server` is a service module for `ojuny-modular-server`. It
runs the Nextcloud Whiteboard websocket backend, installs the Whiteboard app and
proxies the backend under the existing Nextcloud host at `/whiteboard/`.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `nextcloud`

The dependency page is installed automatically.

## Install and enable

```console
server-modules install ojuny-server-modules:nextcloud-whiteboard-server
```

Enable Nextcloud first, then enable this page and rebuild. The Whiteboard app is
installed and configured with the backend URL and shared JWT secret.

## Ports and DNS

- Loopback backend port: `3004`.
- The backend is served through Nextcloud at
  `http://<nextcloud-host>/whiteboard/` with WebSocket support. It has no
  separate public host name.

## Data

- Whiteboard backend state: the default
  `/var/lib/whiteboard` state directory.
- Generated JWT environment file:
  `/var/lib/ojuny/nextcloud-whiteboard-server/jwt.env`.

## Secrets

`ojuny-nextcloud-whiteboard-secrets.service` generates `JWT_SECRET_KEY` with
mode `0600` when the file is missing. The same secret is written into the
Nextcloud Whiteboard app configuration. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:nextcloud-whiteboard-server
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Board recording requires Chromium and ffmpeg on the host and is not
  provisioned by the module.
