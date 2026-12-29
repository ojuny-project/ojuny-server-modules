# Vaultwarden

`vaultwarden` is a service module for `ojuny-modular-server`. It runs the
lightweight Bitwarden-compatible password vault with its web interface.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `postgresql`: optional database backend. Enable `usePostgresql` to store the
  vault in PostgreSQL instead of the default SQLite database.
- `passbolt` and `bitwarden-official`: alternative password managers. No
  automatic wiring is required.

## Install and enable

```console
server-modules install ojuny-server-modules:vaultwarden
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Web port: `8222`.
- Internal name: `vaultwarden.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`. The web vault needs a secure context; use the
  reverse proxy or another TLS terminator for non-localhost clients.

## Data

- Vault data: `/var/lib/vaultwarden` by default, owned by the `vaultwarden`
  system user.
- Admin token environment file: `/var/lib/ojuny/vaultwarden/admin.env`.

## Secrets

`ojuny-vaultwarden-secrets.service` appends a random `ADMIN_TOKEN` to the
environment file when it is missing. Additional Vaultwarden environment
variables, such as SMTP credentials, can be added to the same file.

## Remove

```console
server-modules remove ojuny-server-modules:vaultwarden
```

Disable the page first and rebuild. Remove `/var/lib/vaultwarden` and
`/var/lib/ojuny/vaultwarden` separately when the vault is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- PostgreSQL mode uses the local PostgreSQL instance; an external database can
  be configured through the `services.vaultwarden` options when needed.
