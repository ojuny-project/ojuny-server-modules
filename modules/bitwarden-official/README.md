# Bitwarden (official)

`bitwarden-official` is a service module for `ojuny-modular-server`. It runs
the official Bitwarden Lite OCI image as a single self-hosted stack backed by
PostgreSQL.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

## Integrations

- `vaultwarden`
- `passbolt`

## Install and enable

Obtain an installation ID and key from <https://bitwarden.com/host/>, set
`installation_id`, `installation_key` and `public_host`, then:

```console
server-modules install ojuny-server-modules:bitwarden-official
```

Enable the page, enable PostgreSQL, and rebuild. `public_host` is required
because Bitwarden clients require HTTPS; the core reverse proxy terminates TLS.

## Ports and DNS

- Port: `8087`.
- Internal name: `bitwarden.<server-hostname>.<domain>`.
- Public HTTPS name: `public_host`.
- Exposure: `proxy` by default; direct exposure is not useful without TLS.

## Data

- Configuration, attachments and keys: `/var/lib/ojuny/bitwarden/config`.
- Logs: `/var/lib/ojuny/bitwarden/logs`.
- Database: `bitwarden` in the shared PostgreSQL instance.

## Secrets

`ojuny-bitwarden-secrets.service` generates the PostgreSQL password and writes
the container environment file. `BW_INSTALLATION_ID` and `BW_INSTALLATION_KEY`
come from the page options. The vault master password is never stored by this
module.

## Remove

```console
server-modules remove ojuny-server-modules:bitwarden-official
```

Disable the page first and rebuild. Database and config cleanup is manual.

## Limits

- No backup field.
- No Docker page dependency; the module declares its own OCI container.
- Built-in container backups are disabled; manage data protection separately.
