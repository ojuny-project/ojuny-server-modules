# Headplane

`headplane` is a service module for `ojuny-modular-server`. It runs the
Headplane web administration UI for Headscale.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `headscale`

The dependency page is installed automatically. Headplane connects to the local
Headscale HTTP API and reuses its service user.

## Install and enable

```console
server-modules install ojuny-server-modules:headplane
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `3006`.
- Internal name: `headplane.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` or `baseUrl` when using OIDC so callback URLs match the
external address.

## Data

- `/var/lib/ojuny/headplane`: Headplane data and optional agent state.

## Secrets

`ojuny-headplane-secrets.service` generates the 32-character cookie secret in
`/var/lib/ojuny/headplane/cookie-secret` when `generateCookieSecret` is
enabled. No secret is stored in the flake.

For OIDC login, proxy authentication or the agent, create a Headscale API key
with `headscale apikeys create`, store it in a root-readable file outside the
flake, and point `headscaleApiKeyFile` at it.

## Remove

```console
server-modules remove ojuny-server-modules:headplane
```

Disable the page first and rebuild. Remove `/var/lib/ojuny/headplane` separately
when its data is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Keycloak and Authelia integration is not configured automatically.
