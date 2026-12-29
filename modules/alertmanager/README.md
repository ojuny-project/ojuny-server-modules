# Alertmanager

`alertmanager` is a service module for `ojuny-modular-server`. It runs
Prometheus Alertmanager for alert routing, deduplication and silencing, and
adds itself to the Prometheus alertmanagers configured by the monitoring module.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `monitoring`

## Integrations

- `karma`
- `alerta`
- `ntfy-sh`
- `gotify`

Set `webhook_url` to route the default receiver to a notifier or incident
service. When it is null, the default receiver is a valid null receiver so the
web UI and silencing APIs still work.

## Install and enable

```console
server-modules install ojuny-server-modules:alertmanager
```

Enable the page and rebuild. The monitoring module must also be enabled.

## Ports and DNS

- Port: `9093`.
- Internal name: `alertmanager.<server-hostname>.<domain>`.
- Exposure: `proxy` by default or `direct`.

## Data

- Alertmanager silences and notification log: managed by the NixOS
  `services.prometheus.alertmanager` state directory under `/var/lib/alertmanager`.

## Secrets

The default configuration has no credentials. If a webhook receiver needs a
secret URL, keep it in a file outside the flake or configure Alertmanager
directly.

## Remove

```console
server-modules remove ojuny-server-modules:alertmanager
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Alerting rules themselves are not shipped by this module.
