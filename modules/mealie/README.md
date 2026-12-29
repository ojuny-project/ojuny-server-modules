# Mealie

`mealie` is a service module for `ojuny-modular-server`. It runs the Mealie
recipe manager and meal planner backed by the shared PostgreSQL service.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Enable the PostgreSQL page
before enabling Mealie.

## Install and enable

```console
server-modules install ojuny-server-modules:mealie
```

Enable the PostgreSQL page, then enable Mealie on its page and rebuild.

## Ports and DNS

- HTTP port: `9000` by default.
- Internal name: `recipes.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct` through the base reverse proxy.

## Data

- Application data: `/var/lib/mealie`.
- PostgreSQL database: `mealie` owned by role `mealie`.

## Secrets

Mealie has no pre-seeded admin password in the flake. Create the first
administrator from the web UI or through Mealie environment settings. Put any
SMTP or LDAP credentials in `services.mealie.credentialsFile`, not in the page.

## Remove

```console
server-modules remove ojuny-server-modules:mealie
```

Disable the page first and rebuild. The database and `/var/lib/mealie` remain
until removed separately.

## Limits

- No backup field.
- No Docker page dependency.
- Recipe imports and backups from external providers stay manual.
- Registration can be disabled from the page with `allow_signup = false`.
