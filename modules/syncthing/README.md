# Syncthing

`syncthing` is a service module for `ojuny-modular-server`. It runs the
Syncthing peer-to-peer file synchronization daemon with its web UI behind the
reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `resilio-sync` and `seafile` are alternative file synchronization services.

## Install and enable

```console
server-modules install ojuny-server-modules:syncthing
```

Enable the module on the installed page and rebuild. Add devices and shared
folders through the Syncthing web UI.

## Ports and DNS

- Web UI port: `8384`, internal name
  `syncthing.<server-hostname>.<domain>`, exposure `proxy` or `direct`.
- Transfer port: TCP `22000`.
- Discovery ports: UDP `21027` and `22000`.
- The sync ports are opened in the firewall when `openPorts` is enabled.

## Data

- Home, configuration and database directory: `/var/lib/ojuny/syncthing`.
- Shared folders are configured in Syncthing and stay wherever the user places
  them, commonly under the media or shared data roots.

## Secrets

No secret is stored in the page or the metadata. Supply a web UI password file
outside the flake with `guiPasswordFile` when GUI authentication is needed.

## Remove

```console
server-modules remove ojuny-server-modules:syncthing
```

Disable the page first and rebuild. Remove the data directory separately when
device identities and synchronization history are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Folder and device configuration is managed in the Syncthing web UI.
