# ntfy-sh

`ntfy-sh` is a service module for `ojuny-modular-server`. It runs ntfy-sh, an
HTTP and WebSocket push notification server with topics, attachments and
optional access control.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. The optional `uptime-kuma`, `healthchecks`, `alertmanager` and `frigate`
modules can publish notifications to ntfy topics.

## Install and enable

```console
server-modules install ojuny-server-modules:ntfy-sh
```

Enable the module on the installed page and rebuild. Subscribe to topics from
phones or other ntfy clients using the configured base URL.

## Ports and DNS

- HTTP and WebSocket port: `2586`.
- Internal name: `ntfy.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Health endpoint: `/v1/health`.

ntfy listens on loopback in proxy mode and sets `behind-proxy = true`.

## Data

- Auth database, attachment cache and cache database: the default
  `/var/lib/ntfy-sh` state directory.

## Secrets

Access control and tokens are stored in ntfy's own auth database, or passed
through `environmentFile` outside the flake. No secret is stored in the page or
the metadata.

## Remove

```console
server-modules remove ojuny-server-modules:ntfy-sh
```

Disable the page first and rebuild. Remove the state directory separately when
it is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Access control and users must be created with the ntfy CLI or an environment
  file; the module does not create per-topic credentials.
