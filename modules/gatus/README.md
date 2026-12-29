# Gatus

`gatus` is a service module for `ojuny-modular-server`. It runs Gatus as an
endpoint and status monitor. By default it checks the health endpoints of all
enabled proxied services in the service registry.

## Required repositories

- `ojuny-server-modules`

## Dependencies

None.

## Integration

- `ntfy-sh`, `gotify`: optional push notification providers.

## Install and enable

```console
server-modules install ojuny-server-modules:gatus
```

Enable the module on the installed page and rebuild. Add custom endpoints on
the page or with `ojuny.gatus.endpoints`.

## Ports and DNS

- Web port: `8095`.
- Internal name: `gatus.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`.

## Data

Gatus is configured declaratively; it stores no persistent state.

## Secrets

No secret is stored in the page or metadata. Use `services.gatus.environmentFile`
for secrets referenced by custom endpoints.

## Remove

```console
server-modules remove ojuny-server-modules:gatus
```

Disable the page first and rebuild.

## Limits

- No backup field.
- No Docker page dependency.
- Notification providers are not configured automatically.
