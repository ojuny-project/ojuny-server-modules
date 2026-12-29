# Restic REST server

`restic-rest-server` is a service module for `ojuny-modular-server`. It runs a
standalone Restic REST repository server.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `backrest`
- `zerobyte`
- Any of `garage`, `rustfs` or `seaweedfs` for S3-compatible storage.

## Install and enable

```console
server-modules install ojuny-server-modules:restic-rest-server
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8000`.
- Binds to `127.0.0.1` by default.
- Exposure: `local`, `vpn-only` or `direct`.

## Data

- Repositories and configuration: `/var/lib/ojuny/restic-rest-server`.
- Append-only mode is available for immutable backup repositories.

## Secrets

Set `htpasswd_file` to an htpasswd file outside the flake to require HTTP basic
authentication. Rest client credentials and repository passwords are managed by
the backup clients, not by this module.

## Remove

```console
server-modules remove ojuny-server-modules:restic-rest-server
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Authentication is disabled unless `htpasswd_file` is configured.
