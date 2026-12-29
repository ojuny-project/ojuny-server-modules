# MicroBin

`microbin` is a service module for `ojuny-modular-server`. It runs the small
MicroBin pastebin and file sharing service with local storage.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:microbin
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `8080` by default.
- Internal name: `paste.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.

## Data

- Data directory: `/var/lib/microbin`.
- Pastes and uploaded files stay inside the data directory.

## Secrets

Optional basic-auth, admin and uploader passwords are read from an environment
file referenced by `password_file`. Set it to `null` for anonymous public
pastes. No secret is stored in the page.

## Remove

```console
server-modules remove ojuny-server-modules:microbin
```

Disable the page first and rebuild. Remove `/var/lib/microbin` separately when
the stored pastes are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Telemetry is disabled and server listing is hidden.
- MicroBin runs with an ephemeral dynamic user and local state only.
