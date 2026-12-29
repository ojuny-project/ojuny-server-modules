# Linkwarden

`linkwarden` is a service module for `ojuny-modular-server`. It runs Linkwarden
as a collaborative bookmark manager with webpage archiving.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Linkwarden stores its data in
the shared PostgreSQL instance.

## Install and enable

```console
server-modules install ojuny-server-modules:linkwarden
```

Enable PostgreSQL and Linkwarden on their pages and rebuild.

## Ports and DNS

- Port: `3004`.
- Internal name: `linkwarden.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` when authentication callbacks use a public FQDN.

## Data

- Application data and archives: `/var/lib/linkwarden`.
- Cache: `/var/cache/linkwarden`.
- PostgreSQL database: `linkwarden`.
- Generated secret environment file: `/var/lib/ojuny/linkwarden/linkwarden.env`.

## Secrets

`ojuny-linkwarden-secrets.service` generates `NEXTAUTH_SECRET` in the
environment file when it is missing. The PostgreSQL connection uses the local
Unix socket without a password.

## Remove

```console
server-modules remove ojuny-server-modules:linkwarden
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Registration is disabled by default; enable it on the page to create the
  first account, then disable it again.
