# Woodpecker CI server

`woodpecker-server` is a service module for `ojuny-modular-server`. It runs the
Woodpecker CI server with its web UI and gRPC agent endpoint.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `postgresql`

The dependency page is installed automatically. Woodpecker stores its data in
a local PostgreSQL database.

## Integration

The module can be paired with `forgejo`, `gitea` or `gitlab` as SCM providers.
Supply forge OAuth credentials through `environmentFile` and enable the
matching forge in the Woodpecker admin settings.

## Install and enable

```console
server-modules install ojuny-server-modules:woodpecker-server
```

Enable the module on the installed page and rebuild. Configure the forge
connection before enabling agents.

## Ports and DNS

- Web and API port: `8000`.
- Agent gRPC port: `9000`.
- Internal name: `woodpecker.<server-hostname>.<domain>`.
- Exposure: `proxy` or `direct`. The gRPC port listens on `0.0.0.0` so agents
  can connect using the shared agent secret.

## Data

- PostgreSQL database and role: `woodpecker`.
- Persistent service state: `/var/lib/woodpecker-server`.
- Generated secrets: `/var/lib/ojuny/woodpecker/agent-secret.env`.

## Secrets

`ojuny-woodpecker-secrets.service` generates the shared `WOODPECKER_AGENT_SECRET`
and `WOODPECKER_GRPC_SECRET` values in
`/var/lib/ojuny/woodpecker/agent-secret.env`. Forge OAuth secrets belong in the
additional environment file supplied through `environmentFile`.

## Remove

```console
server-modules remove ojuny-server-modules:woodpecker-server
```

Disable the page first and rebuild. Remove agents and the PostgreSQL database
separately when they are no longer needed.

## Limits

- No backup field.
- No Docker page dependency.
- At least one forge must be configured before users can sign in.
