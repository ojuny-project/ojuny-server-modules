# Zerobyte

`zerobyte` is a service module for `ojuny-modular-server`. It runs the Zerobyte
web UI for scheduling Restic-based repository jobs from the host.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `restic-rest-server`: optional Restic repository backend.
- `garage`, `rustfs` or `seaweedfs`: optional S3-compatible repository targets.
  Zerobyte also manages local repositories directly through the NixOS service.

## Install and enable

```console
server-modules install ojuny-server-modules:zerobyte
```

Enable the module on the installed page and rebuild. Open the web UI to add
repositories and volumes.

## Ports and DNS

- Web port: `4096`.
- Internal name: `zerobyte.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

- Application data: `/var/lib/zerobyte` by default, including the database,
  repositories, volume mount metadata and Restic cache.
- Application secret: `/var/lib/ojuny/zerobyte/app-secret`.

## Secrets

`ojuny-zerobyte-secrets.service` generates a random application secret in
`/var/lib/ojuny/zerobyte/app-secret` when the file is empty. Repository
passwords and credentials are entered through the web UI or supplied through
the service environment file. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:zerobyte
```

Disable the page first and rebuild. Remove `/var/lib/zerobyte` and
`/var/lib/ojuny/zerobyte` separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Zerobyte is provided as a normal service module with no automatic backup
  integration or shared backup path. Repository provisioning is explicit
  through the UI or a provisioning file.
