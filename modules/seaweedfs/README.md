# SeaweedFS

`seaweedfs` is a service module for `ojuny-modular-server`. It runs a
package-only SeaweedFS node with master, volume, filer and S3 gateway in one
service, and registers the filer UI and API in the service registry.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

Other modules can use the S3 endpoint and filer backend: `immich`, `ente`,
`outline`, `paperless`, `attic`, `backrest` and `nextcloud`.

## Install and enable

```console
server-modules install ojuny-server-modules:seaweedfs
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- S3 API: `8333` on `127.0.0.1`.
- Filer UI and API: `8888`, internal name
  `seaweedfs.<server-hostname>.<domain>`, exposure `proxy` or `direct`.
- Master port: `9333`; volume port: `8080`.

## Data

- Data directory: `/var/lib/ojuny/seaweedfs`.
- Master metadata, volume data and filer metadata live under the data
  directory.

## Secrets

No secret is stored in the page or the metadata. Supply an S3 identity JSON
file with `s3ConfigFile` when S3 access controls are needed; keep the file
outside the flake.

## Remove

```console
server-modules remove ojuny-server-modules:seaweedfs
```

Disable the page first and rebuild. Remove the data directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- The module runs a single-node SeaweedFS deployment on this host.
