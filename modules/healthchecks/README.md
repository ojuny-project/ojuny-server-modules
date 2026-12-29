# Healthchecks

`healthchecks` is a service module for `ojuny-modular-server`. It runs the
Healthchecks cron and dead-man monitoring service.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Healthchecks uses the shared
PostgreSQL instance with peer authentication.

## Install and enable

```console
server-modules install ojuny-server-modules:healthchecks
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8000`.
- Internal name: `healthchecks.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` when external cron jobs must send pings through the public TLS
proxy.

## Data

- `/var/lib/healthchecks`: static assets and runtime files.
- PostgreSQL database: `healthchecks`.
- Generated secret key: `/var/lib/ojuny/healthchecks/secret-key`.

## Secrets

`ojuny-healthchecks-secrets.service` generates the Django secret key in
`/var/lib/ojuny/healthchecks/secret-key` when `generateSecretKey` is enabled.
No secret is stored in the flake. Configure notification integrations in the
web UI rather than in a page.

## Remove

```console
server-modules remove ojuny-server-modules:healthchecks
```

Disable the page first and rebuild. Remove the PostgreSQL database and data
directories separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional ntfy-sh and Gotify notification integration is not configured
  automatically.
