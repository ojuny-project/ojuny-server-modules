# Media stack

`media-stack` is a service module for `ojuny-modular-server`. It declares the
shared media paths, runs Prowlarr and Bazarr, and provisions the stack through
the service APIs.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The other media pages depend on this one.

## Install and enable

```console
server-modules install ojuny-server-modules:media-stack
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Prowlarr: `9696`, internal name `prowlarr.<server-hostname>.<domain>`.
- Bazarr: `6767`, internal name `bazarr.<server-hostname>.<domain>`.
- Both use the page `expose` value.

## Data

- Library root: `/var/lib/ojuny/media`.
- Download root: `/var/lib/ojuny/media/downloads`.
- Config root: `/var/lib/ojuny/media-config`.
- Generated admin password: `/var/lib/ojuny/media/admin.env`.

## Secrets

`ojuny-media-secrets.service` generates `MEDIA_ADMIN_PASSWORD`. The provisioning
script reads it together with the qBittorrent password file. No secret is
stored in the flake.

## Provisioning

`integrate = true` makes `ojuny-media-provision.service` create root folders,
add qBittorrent as the download client, connect Prowlarr, seed the listed public
indexers and configure Jellyfin and Seerr when those pages are enabled.

## Remove

```console
server-modules remove ojuny-server-modules:media-stack
```

Disable the page first and rebuild. Remove every page that depends on it first.

## Limits

- No backup field.
- No Docker page dependency.
- Credential-based indexers stay manual.
- The module does not download media by itself.
