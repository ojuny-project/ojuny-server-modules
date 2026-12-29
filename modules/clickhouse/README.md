# ClickHouse

`clickhouse` is a service module for `ojuny-modular-server`. It runs the
ClickHouse column-oriented database and exposes its HTTP interface and
Prometheus metrics.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None. Plausible and other analytics modules can use the shared ClickHouse
instance, and the monitoring module can scrape its HTTP health and metrics.

## Install and enable

```console
server-modules install ojuny-server-modules:clickhouse
```

Enable the module on the installed page and rebuild.

## Ports and DNS

- HTTP port: `8123`.
- Native TCP port: `9000`.
- Metrics port: `9363` on loopback.
- Internal name: `clickhouse.<server-hostname>.<domain>`.
- Exposure: `proxy` by default, or `direct`.

## Data

- ClickHouse data and metadata: `/var/lib/clickhouse`.
- Schema and configuration are generated under `/etc/clickhouse-server`.

## Secrets

No secret is stored in the page or metadata. The default local user has no
password unless `default_user_password_sha256` is set to a SHA-256 hash.

## Remove

```console
server-modules remove ojuny-server-modules:clickhouse
```

Disable the page first and rebuild. The data directory remains on disk.

## Limits

- No backup field.
- No Docker page dependency.
- Only HTTP, native TCP and Prometheus metrics are configured explicitly.
