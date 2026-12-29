# Matrix Tuwunel

`matrix-tuwunel` is a service module for `ojuny-modular-server`. It runs the
lightweight Rust Tuwunel Matrix homeserver with embedded storage and no external
database dependency.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:matrix-tuwunel
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP client and federation port: `6167` by default.
- Internal name: `matrix.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.
- Set `server_name` to the public Matrix domain before the first start.

## Data

- State directory: `/var/lib/tuwunel`.
- Embedded database and media store live inside the state directory.

## Secrets

Tuwunel generates its signing key in the state directory on first start. Put
registration tokens or other secrets in an environment file referenced by
`services.matrix-tuwunel.environmentFile`, not in the page.

## Remove

```console
server-modules remove ojuny-server-modules:matrix-tuwunel
```

Disable the page first and rebuild. Remove `/var/lib/tuwunel` separately when
the server data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Federation delegation and TLS certificates are managed outside this module.
- The server name cannot be changed after accounts are created.
