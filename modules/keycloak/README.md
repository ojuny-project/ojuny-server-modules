# Keycloak

`keycloak` is a service module for `ojuny-modular-server`. It runs Keycloak as
an identity and access management server with OIDC and SAML support.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Keycloak stores its data in the
shared PostgreSQL instance over the local Unix socket.

## Install and enable

```console
server-modules install ojuny-server-modules:keycloak
```

Enable PostgreSQL and Keycloak on their pages and rebuild.

## Ports and DNS

- Loopback port: `8082`.
- Internal name: `keycloak.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` when clients use a public FQDN as the issuer URL.

## Data

- PostgreSQL database: `keycloak`.

## Secrets

`ojuny-keycloak-secrets.service` generates
`KC_BOOTSTRAP_ADMIN_PASSWORD` in `/var/lib/ojuny/keycloak/admin.env`. The
bootstrap administrator is `admin` and the password is loaded from the
environment file at startup. Change it after the first sign-in.

## Remove

```console
server-modules remove ojuny-server-modules:keycloak
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Realms, clients, and users are managed through the Keycloak administration
  interface or realm files.
