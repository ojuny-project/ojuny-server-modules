# Gitea Actions Runner

`gitea-actions-runner` is a service module for `ojuny-modular-server`. It runs
the legacy-compatible Gitea Actions runner for a Gitea instance.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `gitea`

The dependency page is installed automatically. Gitea must be enabled.

## Integration

- `woodpecker-server`: optional alternative CI server.

## Install and enable

```console
server-modules install ojuny-server-modules:gitea-actions-runner
```

Create a runner in Gitea, write its token to `token_file`, then enable the page
and rebuild. The runner registers itself on first start.

## Ports and DNS

The runner makes outbound connections only. It registers locally with
`expose = "local"`, `port = 0` and no dashboard entry.

## Data

Runner state lives in the `gitea-runner` systemd state directory under
`/var/lib/gitea-runner/<instance>`.

## Secrets

The token file contains the runner token and is loaded by systemd as a
credential. Keep it readable only by root and systemd. Do not put the token in
the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:gitea-actions-runner
```

Disable the page first and rebuild. Delete the runner in Gitea separately.

## Limits

- No backup field.
- No Docker page dependency.
- Docker labels require the Docker daemon, which the base server provides.
