# Transmission

`transmission` is a service module for `ojuny-modular-server`. It runs the
Transmission BitTorrent daemon with its web interface behind the reverse proxy.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `media-stack` supplies the shared media and download paths.
- `media-downloads` and `readarr` can hand downloads to Transmission.

## Install and enable

```console
server-modules install ojuny-server-modules:transmission
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web UI and RPC port: `9091` on loopback, internal name
  `transmission.<server-hostname>.<domain>`, exposure `proxy`.
- Peer port: `51413` TCP and UDP, opened in the firewall when
  `openPeerPorts` is enabled.

## Data

- Configuration and state: `/var/lib/ojuny/transmission`.
- Downloads: `/var/lib/ojuny/media/downloads` by default, matching the media
  stack download root. Incomplete downloads use the `.incomplete` subdirectory.

## Secrets

No secret is stored in the page or the metadata. RPC authentication is
disabled on the loopback listener because access goes through the reverse
proxy and a public host mask is not enabled by default.

## Remove

```console
server-modules remove ojuny-server-modules:transmission
```

Disable the page first and rebuild. Remove the state and download directories
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Web UI authentication is not enabled by default; restrict access to the
  reverse proxy or add credentials in Transmission configuration.
