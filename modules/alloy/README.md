# Grafana Alloy

`alloy` is a service module for `ojuny-modular-server`. It runs Grafana Alloy
to ship systemd journal logs to Loki and host metrics to a Prometheus
remote-write endpoint.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integrations

- `loki`
- `monitoring`

Set `loki_url` to push journal logs and `prometheus_url` to remote-write host
metrics. At least one destination must be set before the page can be enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:alloy
```

Enable the page, provide at least one destination URL, and rebuild.

## Ports and DNS

- Alloy HTTP UI and metrics port: `12345`.
- Internal name: `alloy.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, `direct`, or `local`.

## Data

Alloy uses its systemd state directory for component state. The generated
configuration lives at `/etc/alloy/config.alloy` as a Nix-managed file.

## Secrets

No credentials are stored by default. If a destination needs auth headers or
credentials, configure them through an Alloy environment file outside the
flake.

## Remove

```console
server-modules remove ojuny-server-modules:alloy
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- The generated configuration only covers journal logs and Unix host metrics.
