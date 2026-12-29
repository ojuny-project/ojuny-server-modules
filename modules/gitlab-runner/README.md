# GitLab Runner

`gitlab-runner` is a service module for `ojuny-modular-server`. It runs a
GitLab CI runner with Docker or shell execution.

## Required repositories

- `ojuny-server-modules`

## Dependencies

- `gitlab`

The dependency page is installed automatically. GitLab must be enabled.

## Install and enable

```console
server-modules install ojuny-server-modules:gitlab-runner
```

Create a runner in GitLab and write an environment file containing
`CI_SERVER_URL=...` and `CI_SERVER_TOKEN=...` to `token_file`, readable only by
the `gitlab-runner` user. Enable the page and rebuild.

## Ports and DNS

The runner makes outbound connections only. It registers locally with
`expose = "local"`, `port = 0` and no dashboard entry.

## Data

Runner configuration and build state live in `/var/lib/gitlab-runner`.

## Secrets

The runner authentication token file is supplied outside the flake. Do not put
the token in the page or metadata.

## Remove

```console
server-modules remove ojuny-server-modules:gitlab-runner
```

Disable the page first and rebuild. Remove the runner in GitLab separately.

## Limits

- No backup field.
- No Docker page dependency.
- The Docker executor needs the Docker daemon on the host.
