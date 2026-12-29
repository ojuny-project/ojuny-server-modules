# Authelia

`authelia` is a service module for `ojuny-modular-server`. It runs Authelia as
an SSO and forward-auth portal backed by Redis sessions and the base LDAP
directory.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `redis`

## Integrations

- `nextcloud`
- `forgejo`
- `gitea`
- `outline`

## Install and enable

```console
server-modules install ojuny-server-modules:authelia
```

Enable the page, enable the shared Redis page, and rebuild. The base LDAP
service must be available; users and groups are read from
`ou=people,<baseDn>` and `ou=groups,<baseDn>`.

## Ports and DNS

- Port: `9091`.
- Internal name: `auth.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Secrets, SQLite database and notification file:
  `/var/lib/ojuny/authelia`.

## Secrets

`ojuny-authelia-secrets.service` generates the JWT, storage encryption and
session secrets, extracts the LDAP bind password into a dedicated file, and
sets owner-only permissions. No secret is stored in the flake.

## Remove

```console
server-modules remove ojuny-server-modules:authelia
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- OIDC client definitions and access-control rules beyond the default policy are
  configured through the shared Authelia settings if needed.
