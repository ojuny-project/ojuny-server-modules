# HedgeDoc

`hedgedoc` is a service module for `ojuny-modular-server`. It runs the
collaborative HedgeDoc Markdown editor with real-time editing.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. HedgeDoc uses the shared
PostgreSQL instance with peer authentication.

## Install and enable

```console
server-modules install ojuny-server-modules:hedgedoc
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `3005`.
- Internal name: `hedgedoc.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` to serve a public FQDN with the public TLS certificate.

## Data

- `/var/lib/hedgedoc`: uploads and runtime state.
- PostgreSQL database: `hedgedoc`.

## Secrets

No secret is stored in the flake. The database connection uses local peer
authentication for the `hedgedoc` system user and database role.

## Remove

```console
server-modules remove ojuny-server-modules:hedgedoc
```

Disable the page first and rebuild. Remove the PostgreSQL database and uploaded
files separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Nextcloud and Cryptpad integration is not configured automatically.
