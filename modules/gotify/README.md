# Gotify

`gotify` is a service module for `ojuny-modular-server`. It runs a self-hosted
push notification server with application tokens.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:gotify
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Port: `8082`.
- Internal name: `gotify.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

Set `publicHost` when external clients must reach the push endpoint through the
public TLS proxy.

## Data

- `/var/lib/gotify-server` by default: SQLite database and uploaded
  application images. The directory name follows `stateDirectoryName`.

## Secrets

No secret is stored in the flake. Change the administrator password after the
first login and create application tokens in the Gotify web UI.

## Remove

```console
server-modules remove ojuny-server-modules:gotify
```

Disable the page first and rebuild. Remove the state directory separately when
notification history is no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- Optional Uptime Kuma, Healthchecks, Alertmanager and Frigate integration is
  not configured automatically.
