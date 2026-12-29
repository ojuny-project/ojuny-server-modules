# Gokapi

`gokapi` is a service module for `ojuny-modular-server`. It runs a simple
expiring file sharing server with admin management.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:gokapi
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8083`.
- Internal name: `gokapi.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` to serve a public FQDN with the public TLS certificate.

## Data

- `/var/lib/gokapi`: Gokapi configuration and uploaded file data.

Set `mutableSettings` to `false` to keep all configuration declarative and
overwrite UI changes on restart.

## Secrets

No secret is stored in the flake. The admin password and configuration are
created on first run in the Gokapi state directory.

## Remove

```console
server-modules remove ojuny-server-modules:gokapi
```

Disable the page first and rebuild. Remove `/var/lib/gokapi` separately when
stored files are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Pairdrop and Send integration is not configured automatically.
