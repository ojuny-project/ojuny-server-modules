# cross-seed

`cross-seed` is a service module for `ojuny-modular-server`. It runs the
cross-seeding daemon that matches existing torrents against trackers and
injects matches into the configured download client.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. When `media-stack` is enabled, the data and link directories default to
its download root. When `media-downloads` is enabled, the qBittorrent
`BT_backup` directory is derived automatically when `torrentDir` is unset.

## Install and enable

```console
server-modules install ojuny-server-modules:cross-seed
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- API port: `2468`.
- Internal name: `cross-seed.<server-hostname>.<domain>`.
- Exposure: `proxy` through Caddy.

## Data

- Configuration and output: `/var/lib/ojuny/cross-seed`.
- Matching data and link directories: the configured `dataDirs` and
  `linkDirs`, or the media stack download root.

## Secrets

The cross-seed API key and tracker credentials belong in the JSON file
selected by `settingsFile`; it is loaded at runtime and is not stored in the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:cross-seed
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Hardlinks require data, link and torrent directories to share a filesystem.
