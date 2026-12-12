# Monitoring

`monitoring` is a service module for `ojuny-modular-server`. It runs Glances,
Prometheus and Grafana, and generates a dashboard from the service registry.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Install and enable

```console
server-modules install ojuny-server-modules:monitoring
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- Glances: `61208`, internal name `monitoring.<server-hostname>.<domain>`.
- Prometheus: `9090`, internal name `prometheus.<server-hostname>.<domain>`.
- Grafana: `3002`, internal name `grafana.<server-hostname>.<domain>`.
- Glances uses the page `expose` value. Prometheus and Grafana use `proxy`.

## Data

- Prometheus data: the default `services.prometheus` state directory.
- Grafana data: `/var/lib/grafana`.
- Grafana secret file: `/var/lib/ojuny/grafana/admin.env`.
- Generated Grafana dashboard: a store path built from the page layout.

## Secrets

`ojuny-grafana-secrets.service` generates `GF_SECURITY_ADMIN_PASSWORD` and
`GF_SECURITY_SECRET_KEY` in the Grafana secret file. Grafana also reads the base
LDAP configuration.

## Remove

```console
server-modules remove ojuny-server-modules:monitoring
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Prometheus only scrapes this host and the registry health checks.
- Glances, Prometheus and Grafana are separate switches on the page.
