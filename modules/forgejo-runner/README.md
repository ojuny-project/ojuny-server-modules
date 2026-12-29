# Forgejo Actions Runner

`forgejo-runner` is a service module for `ojuny-modular-server`. It runs a
Forgejo Actions runner instance with Docker or host executors.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `forgejo`

The dependency page is installed automatically. Forgejo must be enabled.

## Integration

- `woodpecker-server`: optional alternative CI server.

## Install and enable

```console
server-modules install ojuny-server-modules:forgejo-runner
```

Register a runner in Forgejo, copy its UUID and token, then set `runner_uuid`
and write the token to `token_file`. Enable the page and rebuild.

## Ports and DNS

The runner makes outbound connections only. It registers locally with
`expose = "local"`, `port = 0` and no dashboard entry.

## Data

Runner state lives in the `forgejo-runner` systemd state directory under
`/var/lib/forgejo-runner/<instance>`.

## Secrets

The token file contains only the runner token and is loaded by systemd as a
credential. It should be readable by root and systemd only. Do not put the
token in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:forgejo-runner
```

Disable the page first and rebuild. Unregister the runner in Forgejo separately.

## Limits

- No backup field.
- No Docker page dependency.
- At least one label must be configured; container labels require Docker.
