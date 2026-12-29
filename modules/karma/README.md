# Karma

`karma` is a service module for `ojuny-modular-server`. It runs the Karma
dashboard for grouping, silencing, and acknowledging Alertmanager alerts.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `alertmanager`

The dependency page is installed automatically. Karma connects to the local
shared Alertmanager port by default.

## Install and enable

```console
server-modules install ojuny-server-modules:karma
```

Enable Alertmanager and Karma on their pages and rebuild.

## Ports and DNS

- Port: `8086`.
- Internal name: `karma.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.
- Alertmanager URL defaults to `http://127.0.0.1:9093` unless overridden.

## Data

Karma is stateless and keeps no persistent data directory. Silences and
acknowledgements are stored by Alertmanager.

## Secrets

No secret is stored in the page or metadata. Access control is provided by the
reverse proxy and Alertmanager.

## Remove

```console
server-modules remove ojuny-server-modules:karma
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Karma waits for its configured Alertmanager servers before serving.
